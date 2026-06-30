#!/bin/bash
#
# clipsnap installer
#
# Installs the clipboard-image watcher as a per-user LaunchAgent so it starts
# at login and keeps running. Usage:
#
#   ./install.sh [destination-folder]
#
# destination-folder defaults to ~/Desktop/Clips. Example:
#
#   ./install.sh ~/Pictures/Clipboard
#
set -euo pipefail

LABEL="com.clipsnap.watcher"
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DIR="$HOME/Library/Application Support/clipsnap"
SCRIPT_DEST="$INSTALL_DIR/clipboard-image-watcher.js"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
LOG="$HOME/Library/Logs/clipsnap.log"

# Resolve the save folder to an absolute path.
RAW_DIR="${1:-$HOME/Desktop/Clips}"
RAW_DIR="${RAW_DIR/#\~/$HOME}"
mkdir -p "$RAW_DIR"
SAVE_DIR="$(cd "$RAW_DIR" && pwd)"

echo "clipsnap: installing…"
echo "  save folder: $SAVE_DIR"

# 1. Install the watcher script.
mkdir -p "$INSTALL_DIR"
cp "$SRC_DIR/clipboard-image-watcher.js" "$SCRIPT_DEST"

# 2. Write the LaunchAgent plist.
mkdir -p "$HOME/Library/LaunchAgents"
cat > "$PLIST" <<PLISTEOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>$LABEL</string>
    <key>ProgramArguments</key>
    <array>
        <string>/usr/bin/osascript</string>
        <string>-l</string>
        <string>JavaScript</string>
        <string>$SCRIPT_DEST</string>
    </array>
    <key>EnvironmentVariables</key>
    <dict>
        <key>CLIP_SAVE_DIR</key>
        <string>$SAVE_DIR</string>
    </dict>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <true/>
    <key>ProcessType</key>
    <string>Background</string>
    <key>StandardOutPath</key>
    <string>$LOG</string>
    <key>StandardErrorPath</key>
    <string>$LOG</string>
</dict>
</plist>
PLISTEOF

# 3. (Re)load the agent.
launchctl bootout "gui/$(id -u)" "$PLIST" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$PLIST"

echo "clipsnap: installed and running."
echo "  Copy any image and it will appear in: $SAVE_DIR"
echo "  First time, macOS may ask to allow access to that folder — click OK."
echo "  Logs: $LOG"
echo "  Uninstall with: ./uninstall.sh"
