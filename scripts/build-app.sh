#!/usr/bin/env bash
# Builds build/NoTouchy.app.  UNIVERSAL=1 builds for both Apple Silicon and Intel.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

APP="build/NoTouchy.app"
ARCHS=()
if [[ "${UNIVERSAL:-0}" == "1" ]]; then ARCHS=(--arch arm64 --arch x86_64); fi

echo "› compiling…"
swift build -c release ${ARCHS[@]+"${ARCHS[@]}"}
BIN_DIR="$(swift build -c release ${ARCHS[@]+"${ARCHS[@]}"} --show-bin-path)"

[[ -f Resources/AppIcon.icns ]] || scripts/make-icon.sh

echo "› bundling…"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN_DIR/NoTouchy" "$APP/Contents/MacOS/NoTouchy"
cp Resources/Info.plist "$APP/Contents/Info.plist"
cp Resources/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"

# Ad-hoc signature: enough to run locally and to get an Accessibility permission entry.
codesign --force --sign - --timestamp=none "$APP"
echo "✓ $APP"
