#!/usr/bin/env bash
# Regenerates Resources/AppIcon.icns from scripts/IconArt.swift.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

swift scripts/IconArt.swift "$TMP/icon-1024.png" >/dev/null
SET="$TMP/AppIcon.iconset"
mkdir -p "$SET"
for px in 16 32 128 256 512; do
  sips -z $px $px "$TMP/icon-1024.png" --out "$SET/icon_${px}x${px}.png" >/dev/null
  sips -z $((px * 2)) $((px * 2)) "$TMP/icon-1024.png" --out "$SET/icon_${px}x${px}@2x.png" >/dev/null
done
iconutil -c icns "$SET" -o Resources/AppIcon.icns
cp "$TMP/icon-1024.png" docs/icon.png
echo "✓ Resources/AppIcon.icns"
