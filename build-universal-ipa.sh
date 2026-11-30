#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$PROJECT_DIR"
command -v xcodegen >/dev/null || { echo "Install XcodeGen: brew install xcodegen" >&2; exit 1; }
command -v xcodebuild >/dev/null || { echo "Run this on macOS with Xcode installed." >&2; exit 1; }

xcodegen generate --spec project-universal.yml --project CRAnalyzerUniversal.xcodeproj
rm -rf build/UniversalPayload build/universal-ipa build/UniversalDerivedData
mkdir -p build/UniversalPayload/Payload build/universal-ipa

xcodebuild -project CRAnalyzerUniversal.xcodeproj \
  -scheme CRAnalyzer \
  -configuration Release \
  -sdk iphoneos \
  -derivedDataPath "$PROJECT_DIR/build/UniversalDerivedData" \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  DEVELOPMENT_TEAM= \
  build

APP_PATH="$PROJECT_DIR/build/UniversalDerivedData/Build/Products/Release-iphoneos/CRAnalyzer.app"
if [ ! -d "$APP_PATH" ]; then
  echo "Build succeeded but CRAnalyzer.app was not found at $APP_PATH" >&2
  exit 1
fi
cp -R "$APP_PATH" build/UniversalPayload/Payload/CRAnalyzer.app
(cd build/UniversalPayload && zip -qr ../universal-ipa/CRAnalyzer-universal.ipa Payload)
echo "Universal unsigned IPA: $PROJECT_DIR/build/universal-ipa/CRAnalyzer-universal.ipa"
