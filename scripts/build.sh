#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ $# -gt 1 ]]; then
  echo "usage: $0 [--dev|--prod]" >&2
  exit 2
fi
case "${1:---dev}" in
  --dev|dev)
    APP_NAME="OkBrainMacOSAgent-Dev"
    SOURCE_PLIST="$ROOT_DIR/Info-Dev.plist"
    ;;
  --prod|prod)
    APP_NAME="OkBrainMacOSAgent"
    SOURCE_PLIST="$ROOT_DIR/Info.plist"
    ;;
  *)
    echo "usage: $0 [--dev|--prod]" >&2
    exit 2
    ;;
esac

APP_BUNDLE="$ROOT_DIR/dist/$APP_NAME.app"
APP_CONTENTS="$APP_BUNDLE/Contents"
APP_MACOS="$APP_CONTENTS/MacOS"
APP_RESOURCES="$APP_CONTENTS/Resources"

swift build --package-path "$ROOT_DIR"
BUILD_DIR="$(swift build --package-path "$ROOT_DIR" --show-bin-path)"

rm -rf "$APP_BUNDLE"
mkdir -p "$APP_MACOS" "$APP_RESOURCES"
install -m 755 "$BUILD_DIR/OkBrainMacOSAgent" "$APP_MACOS/$APP_NAME"
cp "$SOURCE_PLIST" "$APP_CONTENTS/Info.plist"
/usr/bin/plutil -lint "$APP_CONTENTS/Info.plist" >/dev/null
/usr/bin/swift "$ROOT_DIR/scripts/generate_app_icon.swift" "$APP_RESOURCES/$APP_NAME.icns" brain.head.profile
/usr/bin/codesign --force --sign "${CODESIGN_IDENTITY:--}" "$APP_BUNDLE"

echo "Built $APP_BUNDLE"
