#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
: "${SIGNING_IDENTITY:?Provide a Developer ID Application identity}"
: "${NOTARY_PROFILE:?Provide an existing notarytool keychain profile}"
APP="build/Skydive Wake.app"
codesign --verify --deep --strict "$APP"
codesign -dv "$APP" 2>&1 | grep -Fq 'Authority=Developer ID Application:' || { echo 'The App does not have a Developer ID Application signature.' >&2; exit 1; }
mkdir -p dist
ditto -c -k --keepParent "$APP" dist/notarization-app.zip
xcrun notarytool submit dist/notarization-app.zip --keychain-profile "$NOTARY_PROFILE" --wait
xcrun stapler staple "$APP"
xcrun stapler validate "$APP"
SIGNING_IDENTITY="$SIGNING_IDENTITY" scripts/package-dmg.sh
VERSION=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$APP/Contents/Info.plist")
DMG="dist/SkydiveWake-$VERSION-arm64.dmg"
codesign --force --sign "$SIGNING_IDENTITY" --timestamp "$DMG"
xcrun notarytool submit "$DMG" --keychain-profile "$NOTARY_PROFILE" --wait
xcrun stapler staple "$DMG"
spctl --assess --type execute --verbose "$APP"
(cd dist && shasum -a 256 "$(basename "$DMG")" > "$(basename "$DMG").sha256")
