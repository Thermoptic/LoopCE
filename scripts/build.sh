#!/bin/bash
# Builds build/LoopCE.app with swiftc directly. Needs only the Command Line Tools (Xcode 12.4 on Catalina).
#
# Usage:  bash scripts/build.sh          optimized build
#         bash scripts/build.sh debug    faster compile, for fixing errors
#
# Environment:
#   LOOPCE_ARCH            x86_64 (default: this Mac's own architecture) or arm64
#   LOOPCE_SIGN_IDENTITY   code signing identity; default is the one from setup-signing.sh, else ad-hoc
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

MODE="${1:-release}"
ARCH="${LOOPCE_ARCH:-$(uname -m)}"
SDK_PATH="$(xcrun --sdk macosx --show-sdk-path)"
APP="build/LoopCE.app"
CERT_NAME="LoopCE Local Signing"

if [[ "$ARCH" == "arm64" ]]; then TARGET="arm64-apple-macosx11.0"; else TARGET="$ARCH-apple-macosx10.15"; fi
if [[ "$MODE" == "debug" ]]; then
  FLAGS=(-Onone -g)
else
  FLAGS=(-O -whole-module-optimization)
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
codesign --force --sign "${IDENTITY:--}" --identifier com.thermoptic.LoopCE "$APP"
codesign --verify --strict "$APP"

echo "Done: $APP"
if [[ -z "$IDENTITY" ]]; then
  echo "Ad-hoc signed: macOS asks for the Accessibility permission again after every rebuild."
  echo "Run  bash scripts/setup-signing.sh  once to avoid that."
fi
