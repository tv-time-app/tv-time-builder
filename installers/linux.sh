#!/usr/bin/env bash
set -euo pipefail
mkdir -p AppDir/usr/bin AppDir/usr/share/doc/tv-time
tar -xzf tv-time-linux-x86_64.tar.gz -C AppDir/usr/share/doc/tv-time
test "$(head -1 AppDir/usr/share/doc/tv-time/SOURCE)" = "$(git -C app rev-parse HEAD)"
mv AppDir/usr/share/doc/tv-time/tv-time AppDir/usr/bin/
# Iced loads the X11 keyboard backend dynamically, even on minimal desktops.
mkdir -p AppDir/usr/lib
for package in libxkbcommon-x11-0 libxcb-xkb1 libxkbcommon0; do
    apt-get download "$package"
    dpkg-deb -x "${package}_"*.deb "$package"
    cp -a "$package"/usr/lib/x86_64-linux-gnu/*.so.* AppDir/usr/lib/
    cp -L "$package/usr/share/doc/$package/copyright" "AppDir/usr/share/doc/tv-time/$package.txt"
done
cp app/assets/icon.png AppDir/tv-time.png
ln -s tv-time.png AppDir/.DirIcon
cat > AppDir/tv-time.desktop <<'DESKTOP'
[Desktop Entry]
Name=TV Time
Type=Application
Exec=tv-time
Icon=tv-time
Categories=AudioVideo;Video;
Terminal=false
DESKTOP
cat >AppDir/AppRun <<'LAUNCH'
#!/bin/sh
root=$(dirname "$0")
export LD_LIBRARY_PATH="$root/usr/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
exec "$root/usr/bin/tv-time" "$@"
LAUNCH
chmod +x AppDir/AppRun
desktop-file-validate AppDir/tv-time.desktop
curl -fsSL --retry 3 https://github.com/AppImage/type2-runtime/releases/download/continuous/runtime-x86_64 -o runtime
echo '617aa77314d57c8b8e4fae9c3f0b35af7b30d5529cb69e98f64f92510ed98a46  runtime' | sha256sum -c -
out="dist/TV-Time-$VERSION-Linux-x86_64.AppImage"
mksquashfs AppDir filesystem.squashfs -noappend -all-root -comp gzip -no-progress
cat runtime filesystem.squashfs > "$out"
chmod +x "$out"
"$out" --appimage-extract >/dev/null
cmp AppDir/usr/bin/tv-time squashfs-root/usr/bin/tv-time
export TV_TIME_DATA_DIR="$RUNNER_TEMP/profile" ICED_BACKEND=tiny-skia
xvfb-run -a bash -c '
  "$1" --appimage-extract-and-run &
  pid=$!
  trap "kill $pid 2>/dev/null || true" EXIT
  for i in {1..30}; do
    kill -0 "$pid" || exit 1
    if xdotool search --onlyvisible --name "^TV Time$" >/dev/null; then exit 0; fi
    sleep 1
  done
  exit 1
' _ "$out"
