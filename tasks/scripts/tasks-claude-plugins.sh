#!/usr/bin/env bash
set -euo pipefail

# Register the dotfiles plugin marketplace deployed to ~/.claude/marketplace and
# install its plugins at user scope. The claude CLI records both in
# ~/.claude/settings.json under keys the settings merge leaves alone, so this
# runs after claude:merge. Each step is skipped when it is already done.
#
# Usage: tasks-claude-plugins.sh <config_root>

CONFIG_ROOT="${1:?config_root required}"
MARKETPLACE_DIR="$HOME/.claude/marketplace"
MARKETPLACE="dotfiles"
PLUGINS=(agent-row)

deployed_root() {
  local link="$HOME/.claude/CLAUDE.md"
  [ -L "$link" ] || return 1
  (cd "$HOME/.claude" && cd "$(dirname "$(readlink "$link")")" && pwd -P)
}
owner="$(deployed_root || true)"
root="$(cd "$CONFIG_ROOT" && pwd -P)"
if [ -z "$owner" ] || [[ "$owner" != "$root"/hosts/* ]]; then
  echo "⏭️  claude:plugins skipped: ~/.claude is not deployed from $CONFIG_ROOT"
  exit 0
fi

if ! command -v claude &> /dev/null; then
  echo "❌ claude is not on PATH, so the plugins were not installed"
  exit 1
fi

if claude plugin marketplace list --json | jq -e --arg name "$MARKETPLACE" \
  'any(.[]; .name == $name)' > /dev/null; then
  echo "⏭️  Marketplace $MARKETPLACE already added"
else
  claude plugin marketplace add "$MARKETPLACE_DIR"
  echo "✅ Added marketplace $MARKETPLACE"
fi

installed="$(claude plugin list --json)"
for plugin in "${PLUGINS[@]}"; do
  id="$plugin@$MARKETPLACE"
  if jq -e --arg id "$id" 'any(.[]; .id == $id and .scope == "user" and .enabled)' \
    <<< "$installed" > /dev/null; then
    echo "⏭️  $id already installed"
  else
    claude plugin install "$id" --scope user
    echo "✅ Installed $id"
  fi
done
