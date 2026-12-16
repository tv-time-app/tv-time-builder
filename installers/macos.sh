#!/bin/bash
set -euo pipefail
ditto -x -k tv-time-macos-arm64.zip payload
test "$(head -1 payload/SOURCE)" = "$(git -C app rev-parse HEAD)"
codesign --verify --strict --deep "payload/TV Time.app"
mkdir volume
mv "payload/TV Time.app" volume/
ln -s /Applications volume/Applications
mv payload volume/.notices
out="dist/TV-Time-$VERSION-macOS-arm64.dmg"
hdiutil create -ov -format UDZO -fs HFS+ -volname 'TV Time' -srcfolder volume "$out"
hdiutil verify "$out"
