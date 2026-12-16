#!/bin/bash
set -euxo pipefail
cd "$(dirname "$0")/.."
plist=~/Library/LaunchAgents/local.hotkeys.plist

launchctl unload "$plist" 2>/dev/null || true
mkdir -p ~/bin
swiftc -O hotkeys/main.swift -o ~/bin/hotkeys
identity=$(security find-identity -v -p codesigning | grep -oE -m1 '[0-9A-F]{40}' || true)
if [ -n "$identity" ]; then
  codesign -f -s "$identity" ~/bin/hotkeys
fi
cat > "$plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple Computer//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>local.hotkeys</string>
  <key>ProgramArguments</key>
  <array>
    <string>$HOME/bin/hotkeys</string>
  </array>
  <key>RunAtLoad</key>
  <true/>
  <key>KeepAlive</key>
  <true/>
  <key>ProcessType</key>
  <string>Interactive</string>
</dict>
</plist>
EOF
launchctl load "$plist"
