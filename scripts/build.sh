#!/bin/bash
# Builds build/LoopCE.app with swiftc directly. Needs only the Command Line Tools (Xcode 12.4 on Catalina).
#
# Usage:  bash scripts/build.sh          optimized build
#         bash scripts/build.sh debug    faster compile, for fixing errors
#
# Environment:
#   LOOPCE_ARCH            x86_64 (default: this Mac's own architecture) or arm64
#   LOOPCE_SDK             path to the SDK; default is the first installed one that this Swift can use
#   LOOPCE_SIGN_IDENTITY   code signing identity; default is the one from setup-signing.sh, else ad-hoc
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

MODE="${1:-release}"
ARCH="${LOOPCE_ARCH:-$(uname -m)}"
APP="build/LoopCE.app"
CERT_NAME="LoopCE Local Signing"

if [[ "$ARCH" == "arm64" ]]; then TARGET="arm64-apple-macosx11.0"; else TARGET="$ARCH-apple-macosx10.15"; fi
if [[ "$MODE" == "debug" ]]; then
  FLAGS=(-Onone -g)
else
  FLAGS=(-O -whole-module-optimization)
fi

# The Command Line Tools can hold several SDKs, and the default one may be made for a newer Swift than the
# compiler. So try each SDK on a tiny file, and use the first one that this compiler can read.
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT
echo 'import SwiftUI' > "$TMP_DIR/probe.swift"

sdk_works() {
  [[ -d "$1" ]] && swiftc -typecheck -swift-version 5 -target "$TARGET" -sdk "$1" "$TMP_DIR/probe.swift" >/dev/null 2>&1
}

list_sdks() {
  xcrun --sdk macosx --show-sdk-path 2>/dev/null || true
  local dir
  for dir in /Library/Developer/CommandLineTools/SDKs \
    "$(xcode-select -p 2>/dev/null)/Platforms/MacOSX.platform/Developer/SDKs"; do
    ls -d "$dir"/MacOSX*.sdk 2>/dev/null | sort -r || true
  done
}

# The SDK that worked last time is remembered, so the search is only made once
SDK_CACHE="build/sdk-path"

SDK_PATH="${LOOPCE_SDK:-}"
if [[ -z "$SDK_PATH" && -f "$SDK_CACHE" ]]; then
  cached="$(cat "$SDK_CACHE")"
  if sdk_works "$cached"; then SDK_PATH="$cached"; fi
fi
if [[ -z "$SDK_PATH" ]]; then
  echo "Looking for an SDK that fits this Swift version (only needed once)..."
  while IFS= read -r sdk; do
    if sdk_works "$sdk"; then
      SDK_PATH="$sdk"
      mkdir -p build && echo "$sdk" > "$SDK_CACHE"
      break
    fi
  done < <(list_sdks)
fi
if [[ -z "$SDK_PATH" ]]; then
  echo "ERROR: none of the installed SDKs fits this compiler:" >&2
  swiftc --version >&2 || true
  exit 1
fi

SOURCES=()
while IFS= read -r file; do SOURCES+=("$file"); done < <(find Sources/LoopCE -name '*.swift' | sort)

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

echo "Compiling ${#SOURCES[@]} files ($MODE, $TARGET, SDK $SDK_PATH)..."
swiftc -module-name LoopCE -swift-version 5 -target "$TARGET" -sdk "$SDK_PATH" "${FLAGS[@]}" \
  -o "$APP/Contents/MacOS/LoopCE" "${SOURCES[@]}"

cp Info.plist.template "$APP/Contents/Info.plist"
cp Resources/AppIcon.icns Resources/menubarIconx2.png LICENSE "$APP/Contents/Resources/"

IDENTITY="${LOOPCE_SIGN_IDENTITY:-}"
if [[ -z "$IDENTITY" ]]; then
  IDENTITY="$(security find-identity -p codesigning 2>/dev/null \
    | awk -v name="\"$CERT_NAME\"" 'index($0, name) { print $2; exit }' || true)"
fi
if [[ -n "$IDENTITY" ]] && ! codesign --force --sign "$IDENTITY" --identifier com.thermoptic.LoopCE "$APP"; then
  echo "WARNING: macOS didn't let codesign use the certificate, so the app is ad-hoc signed instead."
  echo "WARNING: run  bash scripts/setup-signing.sh  again to fix that."
  IDENTITY=""
fi
if [[ -z "$IDENTITY" ]]; then
  codesign --force --sign - --identifier com.thermoptic.LoopCE "$APP"
fi
codesign --verify --strict "$APP"

echo "Done: $APP"
if [[ -z "$IDENTITY" ]]; then
  echo "Ad-hoc signed: macOS asks for the Accessibility permission again after every rebuild."
  echo "Run  bash scripts/setup-signing.sh  once to avoid that."
fi
