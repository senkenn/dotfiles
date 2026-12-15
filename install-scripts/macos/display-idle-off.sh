#!/bin/bash
set -euo pipefail

echo "=== Installing display-idle-off ==="

label=com.senkenn.display-idle-off
plist="$HOME/Library/LaunchAgents/$label.plist"

mkdir -p "$HOME/.local/bin"
swiftc -O -o "$HOME/.local/bin/display-idle-off" "$HOME/.config/display-idle-off/display-idle-off.swift"

cat > "$plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>KeepAlive</key>
	<true/>
	<key>Label</key>
	<string>$label</string>
	<key>ProgramArguments</key>
	<array>
		<string>$HOME/.local/bin/display-idle-off</string>
	</array>
	<key>RunAtLoad</key>
	<true/>
	<key>StandardErrorPath</key>
	<string>/tmp/display-idle-off.err</string>
</dict>
</plist>
EOF

launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$plist"

echo "=== display-idle-off installation complete ==="
