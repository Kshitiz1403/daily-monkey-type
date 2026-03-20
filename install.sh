#!/bin/bash

# Installation script for MonkeyType daily enforcement system

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DIR="$HOME/bin/monkeytype"
PLIST_FILE="$HOME/Library/LaunchAgents/com.monkeytype.daily-check.plist"
SCRIPT_PATH="$INSTALL_DIR/check_monkeytype.sh"
LOG_FILE="$HOME/Library/Logs/monkeytype-check.log"

echo "Installing MonkeyType Daily Enforcement..."
echo ""

# Create install directory
mkdir -p "$INSTALL_DIR"

# Copy script and config example
cp "$SCRIPT_DIR/check_monkeytype.sh" "$SCRIPT_PATH"
chmod +x "$SCRIPT_PATH"

# Copy config if it doesn't exist
if [ ! -f "$INSTALL_DIR/config.json" ]; then
    cp "$SCRIPT_DIR/config.example.json" "$INSTALL_DIR/config.json"
    echo "Created config.json from example. Please add your Ape Key."
fi

# Create logs directory if needed
mkdir -p "$(dirname "$LOG_FILE")"

# Create launchd plist
cat > "$PLIST_FILE" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.monkeytype.daily-check</string>
    <key>WorkingDirectory</key>
    <string>$INSTALL_DIR</string>
    <key>ProgramArguments</key>
    <array>
        <string>/bin/bash</string>
        <string>-c</string>
        <string>./check_monkeytype.sh</string>
    </array>
    <key>StartInterval</key>
    <integer>1800</integer>
    <key>StandardOutPath</key>
    <string>$LOG_FILE</string>
    <key>StandardErrorPath</key>
    <string>$LOG_FILE</string>
    <key>RunAtLoad</key>
    <true/>
</dict>
</plist>
EOF

# Load the launch agent
launchctl load "$PLIST_FILE"

echo "✓ Installed!"
echo ""
echo "⚠️  IMPORTANT: Set your Ape Key in $INSTALL_DIR/config.json"
echo "   Get it from: https://monkeytype.com/account → Ape Keys"
echo ""
echo "The system will check every 30 minutes and open monkeytype.com if you haven't completed a test today."
echo "View logs: tail -f $LOG_FILE"
echo ""
echo "To uninstall: launchctl unload $PLIST_FILE && rm $PLIST_FILE"
