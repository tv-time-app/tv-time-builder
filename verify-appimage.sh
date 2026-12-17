#!/usr/bin/env bash
set -euo pipefail
export TV_TIME_DATA_DIR="$RUNNER_TEMP/upgrade" ICED_BACKEND=tiny-skia
mkdir "$TV_TIME_DATA_DIR"
touch "$TV_TIME_DATA_DIR/welcome.done"
echo '{"auto_install":true}' > "$TV_TIME_DATA_DIR/desktop.json"
image="$PWD/dist/TV-Time-0.0.0-Linux-x86_64.AppImage"
chmod 751 "$image"
"$image" --appimage-extract-and-run &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
for _ in {1..120}; do
    kill -0 "$pid"
    if cmp -s "$image" expected; then break; fi
    sleep 1
done
cmp "$image" expected
test "$(stat -c %a "$image")" = 751
kill "$pid"
wait "$pid" || true
export TV_TIME_DATA_DIR="$RUNNER_TEMP/restart"
mkdir "$TV_TIME_DATA_DIR"
touch "$TV_TIME_DATA_DIR/welcome.done"
"$image" --appimage-extract-and-run &
pid=$!
for _ in {1..30}; do
    kill -0 "$pid"
    if [[ -f "$TV_TIME_DATA_DIR/library.lock" ]] && xdotool search --onlyvisible --name '^TV Time$' >/dev/null; then
        sha256sum "$image" expected
        exit 0
    fi
    sleep 1
done
exit 1
