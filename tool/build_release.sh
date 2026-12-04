#!/usr/bin/env bash
# Builds the signed, obfuscated arm64 APK and archives the debug symbols
# for this version under symbols/<version>/.
#   tool/build_release.sh https://<id>.mockapi.io/api/v1
set -euo pipefail
cd "$(dirname "$0")/.."

GOALS_API="${1:?usage: tool/build_release.sh <GOALS_API base url>}"
VERSION=$(grep '^version:' pubspec.yaml | awk '{print $2}' | cut -d+ -f1)

flutter build apk --release \
  --target-platform android-arm64 \
  --split-per-abi \
  --obfuscate --split-debug-info="symbols/$VERSION" \
  --dart-define=ENV=prod \
  --dart-define=GOALS_API="$GOALS_API"

mkdir -p dist
cp build/app/outputs/flutter-apk/app-arm64-v8a-release.apk "dist/finwise-$VERSION-arm64.apk"
(cd symbols && zip -qr "../dist/finwise-$VERSION-symbols.zip" "$VERSION")
echo "dist/finwise-$VERSION-arm64.apk"
