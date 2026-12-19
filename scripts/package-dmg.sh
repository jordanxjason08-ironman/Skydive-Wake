#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
APP="build/Skydive Wake.app"
[ -d "$APP" ] || { echo 'Build the App first using scripts/build-app.sh.' >&2; exit 1; }
[ -f "$APP/Contents/Resources/Models/silero_vad.onnx" ] || exit 1
codesign --verify --deep --strict "$APP"
mkdir -p dist
STAGING=$(mktemp -d "${TMPDIR:-/tmp}/skydive-wake-dmg.XXXXXX")
trap 'rm -rf "$STAGING"' EXIT
cp -R "$APP" "$STAGING/Skydive Wake.app"
ln -s /Applications "$STAGING/Applications"
cp docs/release/INSTALL-zh.md "$STAGING/安装说明.md"
if [ -f docs/release/INSTALL-en.md ]; then cp docs/release/INSTALL-en.md "$STAGING/Installation-en.md"; fi
VERSION=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$APP/Contents/Info.plist")
OUTPUT="dist/SkydiveWake-$VERSION-arm64-local.dmg"
if [ -n "${SIGNING_IDENTITY:-}" ]; then OUTPUT="dist/SkydiveWake-$VERSION-arm64.dmg"; fi
if [ -e "$OUTPUT" ]; then mv "$OUTPUT" "${OUTPUT%.dmg}-previous-$(date +%Y%m%d-%H%M%S).dmg"; fi
hdiutil create -volname 'Skydive Wake' -srcfolder "$STAGING" -format UDZO "$OUTPUT"
hdiutil verify "$OUTPUT"
(cd dist && shasum -a 256 "$(basename "$OUTPUT")" > "$(basename "$OUTPUT").sha256")
printf '%s\n' "Packaged $OUTPUT"
