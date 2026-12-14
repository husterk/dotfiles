#!/usr/bin/env bash
set -euo pipefail

# Register the dotfiles plugin marketplace and install its plugins at user
# scope. The marketplace is registered at its generated path rather than at
# ~/.claude/marketplace, because Stow makes every file there a symlink into the
# generated tree and Claude Code refuses a plugin file that resolves outside its
# marketplace folder. The claude CLI records both in
# ~/.claude/settings.json under keys the settings merge leaves alone, so this
# runs after claude:merge. Each step is skipped when it is already done.
#
# Usage: tasks-claude-plugins.sh <config_root>

CONFIG_ROOT="${1:?config_root required}"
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

MARKETPLACE_DIR="$owner/marketplace"
registered="$(claude plugin marketplace list --json |
  jq -r --arg name "$MARKETPLACE" '.[] | select(.name == $name) | .path')"
if [ "$registered" = "$MARKETPLACE_DIR" ]; then
  echo "⏭️  Marketplace $MARKETPLACE already added"
else
  # Removing the marketplace also uninstalls its plugins, which the loop below
  # installs again.
  if [ -n "$registered" ]; then
    claude plugin marketplace remove "$MARKETPLACE"
  fi
  claude plugin marketplace add "$MARKETPLACE_DIR"
  echo "✅ Added marketplace $MARKETPLACE at $MARKETPLACE_DIR"
fi

installed="$(claude plugin list --json)"
for plugin in "${PLUGINS[@]}"; do
  id="$plugin@$MARKETPLACE"
  if jq -e --arg id "$id" 'any(.[]; .id == $id and .scope == "user" and .enabled and (.errors | length) == 0)' \
    <<< "$installed" > /dev/null; then
    echo "⏭️  $id already installed"
  else
    claude plugin install "$id" --scope user
    echo "✅ Installed $id"
  fi
done
