#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEST_DIR="$ROOT_DIR/.build/idle-sleep-tests"

for script in "$ROOT_DIR"/scripts/*.sh; do
  bash -n "$script"
done

mkdir -p "$TEST_DIR"
swiftc -parse-as-library \
  "$ROOT_DIR/Sources/OkBrainMacOSAgent/Services/IdleSleepPreventer.swift" \
  "$ROOT_DIR/Tests/IdleSleepPreventionTests/main.swift" \
  -o "$TEST_DIR/IdleSleepPreventionTests"
"$TEST_DIR/IdleSleepPreventionTests"

check_bundle() {
  local variant="$1" name="$2" bundle_id="$3"
  local bundle="$ROOT_DIR/dist/$name.app"
  local plist="$bundle/Contents/Info.plist"
  local resources="$bundle/Contents/Resources"

  "$ROOT_DIR/scripts/build.sh" "--$variant"
  /usr/bin/plutil -lint "$plist"
  test "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$plist")" = "$bundle_id"
  test "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$plist")" = "$name"
  test "$(/usr/libexec/PlistBuddy -c 'Print :LSUIElement' "$plist")" = "true"
  for legacy_key in NSAppleEventsUsageDescription AppEnvironment AppStateDirectoryName; do
    if /usr/libexec/PlistBuddy -c "Print :$legacy_key" "$plist" >/dev/null 2>&1; then
      echo "Unexpected plist key: $legacy_key" >&2
      return 1
    fi
  done
  test -x "$bundle/Contents/MacOS/$name"
  test -f "$resources/$name.icns"
  test "$(ls -A "$resources")" = "$name.icns"
  /usr/bin/codesign --verify --strict "$bundle"
}

check_bundle dev OkBrainMacOSAgent-Dev com.okbrain.macos-agent.dev
check_bundle prod OkBrainMacOSAgent com.okbrain.macos-agent

echo "Tests passed"
