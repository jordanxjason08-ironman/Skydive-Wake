#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
: "${MODEL_DIR:?Set MODEL_DIR to the existing X-ASR model directory}"
: "${RUNTIME_DIR:?Set RUNTIME_DIR to the existing sherpa-onnx native runtime directory}"
: "${VAD_MODEL:?Set VAD_MODEL to the existing silero_vad.onnx file}"
export MODEL_DIR RUNTIME_DIR VAD_MODEL
python3 - <<'PY'
import os,json,hashlib
from pathlib import Path
for row in json.loads(Path('docs/architecture/dependencies.json').read_text())['files']:
    root=Path(os.environ['MODEL_DIR'] if row['group']=='model' else os.environ['RUNTIME_DIR'])
    file=Path(os.environ['VAD_MODEL']) if row['group']=='vad' else root/row['file']
    if not file.is_file() or hashlib.sha256(file.read_bytes()).hexdigest()!=row['sha256']:
        raise SystemExit('Dependency missing or digest mismatch: '+row['file'])
print('Existing dependency digests verified.')
PY
mkdir -p .vendor/lib
cp "$RUNTIME_DIR/lib/libsherpa-onnx-c-api.dylib" "$RUNTIME_DIR/lib/libonnxruntime.dylib" .vendor/lib/
swift build -c release
APP="build/Skydive Wake.app"
if [ -e "$APP" ]; then
    mv "$APP" "build/previous-app-$(date +%Y%m%d-%H%M%S)-$$.app"
fi
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Frameworks" "$APP/Contents/Resources/Models"
cp .build/release/SkydiveWake "$APP/Contents/MacOS/SkydiveWake"
cp Resources/Info.plist "$APP/Contents/Info.plist"
cp .vendor/lib/*.dylib "$APP/Contents/Frameworks/"
cp "$MODEL_DIR/encoder.int8.onnx" "$MODEL_DIR/decoder.onnx" "$MODEL_DIR/joiner.int8.onnx" "$MODEL_DIR/tokens.txt" "$MODEL_DIR/bpe.vocab" "$APP/Contents/Resources/Models/"
cp "$VAD_MODEL" "$APP/Contents/Resources/Models/silero_vad.onnx"
cp -R Resources/Licenses "$APP/Contents/Resources/"
cp LICENSE "$APP/Contents/Resources/Licenses/SkydiveWake-MIT.txt"
swift scripts/icon.swift build/AppIcon.iconset
iconutil -c icns build/AppIcon.iconset -o "$APP/Contents/Resources/AppIcon.icns"
printf '%s\n' '{"origin":"Authored geometric wave mark drawn by scripts/icon.swift; no external image or generated raster source."}' > "$APP/Contents/Resources/AppIcon.icns.json"
install_name_tool -delete_rpath .vendor/lib "$APP/Contents/MacOS/SkydiveWake"
SIGN="${SIGNING_IDENTITY:--}"
for lib in "$APP/Contents/Frameworks/"*.dylib; do
    if [ "$SIGN" = "-" ]; then codesign --force --sign - --timestamp=none "$lib"; else codesign --force --sign "$SIGN" --options runtime --timestamp "$lib"; fi
done
if [ "$SIGN" = "-" ]; then
    codesign --force --sign - --timestamp=none --entitlements Resources/Entitlements.plist "$APP"
    printf '%s\n' 'Local test build; ad-hoc signed; not notarized. Public distribution needs Developer ID and notarization.' > "$APP/Contents/Resources/BUILD-STATUS.txt"
    # Any resource change requires a new outer signature.
    codesign --force --sign - --timestamp=none --entitlements Resources/Entitlements.plist "$APP"
else
    codesign --force --sign "$SIGN" --options runtime --timestamp --entitlements Resources/Entitlements.plist "$APP"
fi
codesign --verify --deep --strict --verbose=2 "$APP"
plutil -lint "$APP/Contents/Info.plist"
printf '%s\n' "Built $APP"
