#!/bin/bash
set -euo pipefail
# Run from the builder checkout. Input binary and output directory are explicit.
binary=${1:?Pass the compiled executable}
dest=${2:?Pass a destination directory}
bundle="$dest/Airlume.app"
mkdir -p "$bundle/Contents/MacOS"
install -m 755 "$binary" "$bundle/Contents/MacOS/airlume"
cat > "$bundle/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleDisplayName</key><string>Airlume</string>
<key>CFBundleName</key><string>Airlume</string>
<key>CFBundleExecutable</key><string>airlume</string>
<key>CFBundleIdentifier</key><string>tv.airlume.desktop</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>${VERSION:-0.1.0}</string>
<key>CFBundleVersion</key><string>${GITHUB_RUN_NUMBER:-1}</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
plutil -lint "$bundle/Contents/Info.plist"
codesign --force --sign - "$bundle"
codesign --verify --strict "$bundle"
