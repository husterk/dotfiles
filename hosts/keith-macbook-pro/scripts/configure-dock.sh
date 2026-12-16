#!/usr/bin/env bash

# ========================================================================
# Configure macOS Dock
# ========================================================================
# This script configures the macOS Dock with a predefined set of applications.
# It removes all existing Dock items and adds specified applications.
#
# Usage: configure-dock.sh <users-path> <username> <dockutil-path>
# Example: configure-dock.sh /Users keithhuster /nix/store/.../bin/dockutil
# ========================================================================

set -e # Exit on error

# ------------------------------------------------------------------------
# Setup Paths & Load Helpers
# ------------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# Load shared script helpers (skip if already sourced by parent)
if ! command -v script_header &> /dev/null; then
  # shellcheck disable=SC1091
  source "${SCRIPT_DIR}/../../../scripts/script-helpers.sh"
fi

# Display script header
script_header "Configure macOS Dock" "Removes all items and adds predefined applications"

# ------------------------------------------------------------------------
# Validate Input Parameters
# ------------------------------------------------------------------------

if [ $# -ne 3 ]; then
  log_error "Invalid number of arguments."
  echo ""
  echo "Usage: $0 <users-path> <username> <dockutil-path>"
  echo "Example: $0 /Users keithhuster /nix/store/.../bin/dockutil"
  exit 1
fi

usersPath="${1}"
username="${2}"
dockutilPath="${3}"
userHomePath="${usersPath}/${username}"

# Validate username exists
if ! id "${username}" &> /dev/null; then
  log_error "User '${username}' does not exist."
  exit 1
fi

# Validate user home directory exists
if [ ! -d "${userHomePath}" ]; then
  log_error "User home directory '${userHomePath}' does not exist."
  exit 1
fi

# Validate dockutil exists
if [ ! -f "${dockutilPath}" ]; then
  log_error "dockutil not found at '${dockutilPath}'."
  log_info "Install dockutil via Homebrew: brew install dockutil"
  exit 1
fi

# ------------------------------------------------------------------------
# Define Dock Applications
# ------------------------------------------------------------------------

# Define applications to add to Dock (in order)
declare -a DOCK_APPS=(
  "/Applications/Google Chrome.app"
  "/System/Applications/Messages.app"
  "/Applications/Fork.app"
  "/Applications/WezTerm.app"
  "/Applications/Claude.app"
  "/Applications/Visual Studio Code.app"
  "/Applications/Passenger.app"
  "/Applications/1Password.app"
  "/Applications/DaVinci Resolve.app"
  "/Applications/Insta360 Studio.app"
  "/System/Applications/Notes.app"
)

# ------------------------------------------------------------------------
# Configure Dock
# ------------------------------------------------------------------------

log_info "Configuring Dock for ${username}..."
echo ""

# Get current dock items as decoded /path/to/.app strings.
# dockutil --list emits TAB-separated rows: <name>\t<url>\t<section>\t<plist>\t<bundle_id>
# The url column is percent-encoded (e.g. file:///Applications/Google%20Chrome.app/),
# so decode it before comparing against DOCK_APPS entries.
log_info "Checking current Dock configuration..."
CURRENT_DOCK_PATHS=()
while IFS=$'\t' read -r _name url _rest; do
  [[ "${url}" == file:///* ]] || continue
  path="${url#file://}"
  path="${path%/}"
  # URL-decode %XX sequences (e.g. %20 -> space) via printf's \x interpretation.
  path="$(printf '%b' "${path//%/\\x}")"
  CURRENT_DOCK_PATHS+=("${path}")
done < <(sudo -u "${username}" "${dockutilPath}" --list "${userHomePath}" 2> /dev/null || true)

# Check if we need to make changes
NEEDS_UPDATE=false
EXPECTED_COUNT=0
for app in "${DOCK_APPS[@]}"; do
  if [ -e "${app}" ]; then
    EXPECTED_COUNT=$((EXPECTED_COUNT + 1))
    found=false
    for current in "${CURRENT_DOCK_PATHS[@]+"${CURRENT_DOCK_PATHS[@]}"}"; do
      if [ "${current}" = "${app}" ]; then
        found=true
        break
      fi
    done
    if [ "${found}" = false ]; then
      NEEDS_UPDATE=true
      break
    fi
  fi
done

# If counts don't match, we need to update
CURRENT_COUNT=${#CURRENT_DOCK_PATHS[@]}
if [ "${CURRENT_COUNT}" -ne "${EXPECTED_COUNT}" ]; then
  NEEDS_UPDATE=true
fi

if [ "${NEEDS_UPDATE}" = false ]; then
  log_success "Dock is already configured correctly."
  echo ""
  log_success "=========================================="
  log_success "Dock configuration complete!"
  log_success "=========================================="
  exit 0
fi

log_info "Dock needs updating..."
echo ""

# Remove all existing Dock items
log_info "Removing all existing Dock items..."
if sudo -u "${username}" "${dockutilPath}" --no-restart --remove all "${userHomePath}" 2> /dev/null; then
  log_success "Cleared existing Dock items."
else
  log_warning "Could not clear Dock (it may already be empty)."
fi

echo ""

# Add applications to Dock
log_info "Adding applications to Dock..."
for app in "${DOCK_APPS[@]}"; do
  if [ -e "${app}" ]; then
    if sudo -u "${username}" "${dockutilPath}" --no-restart --add "${app}" "${userHomePath}" 2> /dev/null; then
      log_success "Added: ${app}"
    else
      log_warning "Failed to add: ${app}"
    fi
  else
    log_warning "Application not found (skipping): ${app}"
  fi
done

echo ""

# Restart Dock to apply changes
log_info "Restarting Dock to apply changes..."
if sudo -u "${username}" killall Dock 2> /dev/null; then
  log_success "Dock restarted successfully."
else
  log_warning "Could not restart Dock (it may not be running)."
fi

script_footer "success"
