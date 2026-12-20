#!/bin/bash
# Renders docs/banner.png (2560×1280) from scripts/banner.html with headless Chrome.
set -euo pipefail
cd "$(dirname "$0")/.."

chrome=""
for app in "Google Chrome" "Chromium" "Brave Browser" "Microsoft Edge"; do
  bin="/Applications/$app.app/Contents/MacOS/$app"
  if [ -x "$bin" ]; then chrome="$bin"; break; fi
done
if [ -z "$chrome" ]; then
  echo "✗ needs Google Chrome, Chromium, Brave or Edge in /Applications" >&2
  exit 1
fi

profile="$(mktemp -d)"
trap 'rm -rf "$profile"' EXIT

"$chrome" --headless=new --disable-gpu --hide-scrollbars --no-first-run \
  --user-data-dir="$profile" \
  --force-device-scale-factor=2 --window-size=1280,640 \
  --virtual-time-budget=4000 \
  --screenshot="$PWD/docs/banner.png" \
  "file://$PWD/scripts/banner.html" >/dev/null 2>&1

echo "✓ docs/banner.png"
