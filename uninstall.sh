#!/bin/bash
#
# clipsnap uninstaller
#
# Stops and removes the LaunchAgent and installed script. Your saved images
# are left untouched.
#
set -euo pipefail

LABEL="com.clipsnap.watcher"
INSTALL_DIR="$HOME/Library/Application Support/clipsnap"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"

echo "clipsnap: uninstalling…"

launchctl bootout "gui/$(id -u)" "$PLIST" 2>/dev/null || true
rm -f "$PLIST"
rm -rf "$INSTALL_DIR"

echo "clipsnap: removed. Saved images were not touched."
