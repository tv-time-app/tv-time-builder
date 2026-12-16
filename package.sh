#!/bin/bash
set -euo pipefail
app=${1:?Pass path to the Airlume application checkout}
dest=${2:?Pass output directory}
here=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$dest"
dest=$(cd "$dest" && pwd)
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
cp "$app/LICENSE" "$app/README.md" "$stage/"
# Preserve the source layout so each bundled asset retains its own license.
(
  cd "$app"
  find assets -type f \
    \( -iname 'OFL*' -o -iname 'LICENSE*' -o -iname 'NOTICE*' \) -print0 |
    while IFS= read -r -d '' notice; do
      mkdir -p "$stage/$(dirname "$notice")"
      cp "$notice" "$stage/$notice"
    done
)
git -C "$app" rev-parse HEAD > "$stage/SOURCE"
git -C "$here" rev-parse HEAD >> "$stage/SOURCE"
(cd "$app" && rustc -Vv) >> "$stage/SOURCE"
export VERSION
VERSION=$(awk -F'"' '/^version = "/ {print $2; exit}' "$app/Cargo.toml")
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
bin="$app/target/release/airlume"
case "$(uname -s)" in
  Darwin)
    bash "$here/macos.sh" "$bin" "$stage" "$app/assets/Airlume.icns"
    ditto -c -k --sequesterRsrc "$stage" "$dest/airlume-macos-$(uname -m).zip"
    ;;
  Linux)
    install -m 755 "$bin" "$stage/"
    tar -C "$stage" -czf "$dest/airlume-linux-$(uname -m).tar.gz" .
    ;;
  MINGW*|MSYS*)
    cp "$bin.exe" "$stage/"
    (cd "$stage" && 7z a -tzip "$dest/airlume-windows-$(uname -m).zip" .)
    ;;
  *) echo "Unsupported platform" >&2; exit 1 ;;
esac
