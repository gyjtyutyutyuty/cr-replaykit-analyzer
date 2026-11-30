#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$PROJECT_DIR"
command -v xcodegen >/dev/null || { echo "Install XcodeGen: brew install xcodegen" >&2; exit 1; }
command -v xcodebuild >/dev/null || { echo "Run this on macOS with Xcode installed." >&2; exit 1; }

xcodegen generate --spec project.yml
rm -rf build/UnsignedPayload build/unsigned-ipa
mkdir -p build/UnsignedPayload/Payload build/unsigned-ipa

xcodebuild -project CRAnalyzer.xcodeproj \
  -scheme CRAnalyzer \
  -configuration Release \
  -sdk iphoneos \
  -derivedDataPath "$PROJECT_DIR/build/DerivedData" \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  DEVELOPMENT_TEAM= \
  build

APP_PATH="$PROJECT_DIR/build/DerivedData/Build/Products/Release-iphoneos/CRAnalyzer.app"
if [ ! -d "$APP_PATH" ]; then
  echo "Build succeeded but CRAnalyzer.app was not found at $APP_PATH" >&2
  exit 1
fi
cp -R "$APP_PATH" build/UnsignedPayload/Payload/CRAnalyzer.app
(cd build/UnsignedPayload && zip -qr ../unsigned-ipa/CRAnalyzer-unsigned.ipa Payload)
echo "Unsigned IPA: $PROJECT_DIR/build/unsigned-ipa/CRAnalyzer-unsigned.ipa"
echo "Sign this IPA with eSign using a certificate/profile that permits the App Group entitlement."
