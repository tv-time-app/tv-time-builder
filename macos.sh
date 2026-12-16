#!/bin/bash
set -euo pipefail
# Accept the binary, destination, and optionally an explicit path to the icon.
binary=${1:?Pass the compiled executable}
dest=${2:?Pass a destination directory}
icon=${3:-$(dirname "$binary")/../../assets/TVTime.icns}
bundle="$dest/TV Time.app"
mkdir -p "$bundle/Contents/MacOS" "$bundle/Contents/Resources"
install -m 644 "$icon" "$bundle/Contents/Resources/TVTime.icns"
install -m 755 "$binary" "$bundle/Contents/MacOS/tv-time"
cat > "$bundle/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleDisplayName</key><string>TV Time</string>
<key>CFBundleName</key><string>TV Time</string>
<key>CFBundleExecutable</key><string>tv-time</string>
<key>CFBundleIdentifier</key><string>tv.airlume.desktop</string>
<key>CFBundleIconFile</key><string>TVTime.icns</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>${VERSION:-0.3.0}</string>
<key>CFBundleVersion</key><string>${GITHUB_RUN_NUMBER:-1}</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
plutil -lint "$bundle/Contents/Info.plist"
codesign --force --sign - "$bundle"
codesign --verify --strict "$bundle"
