#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$PROJECT_DIR"

command -v xcodegen >/dev/null || { echo "Install XcodeGen first: brew install xcodegen" >&2; exit 1; }
command -v xcodebuild >/dev/null || { echo "Run this script on macOS with Xcode installed." >&2; exit 1; }

xcodegen generate --spec project.yml
xcodebuild -project CRAnalyzer.xcodeproj \
  -scheme CRAnalyzer \
  -configuration Release \
  -sdk iphoneos \
  -archivePath "$PROJECT_DIR/build/CRAnalyzer.xcarchive" \
  DEVELOPMENT_TEAM="${DEVELOPMENT_TEAM:?Set DEVELOPMENT_TEAM to your Apple Team ID}" \
  PRODUCT_BUNDLE_IDENTIFIER="${PRODUCT_BUNDLE_IDENTIFIER:-com.jvztxn.cranalyzer}" \
  CODE_SIGN_STYLE=Automatic \
  archive

cat > "$PROJECT_DIR/build/ExportOptions.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>method</key><string>app-store</string>
  <key>signingStyle</key><string>automatic</string>
  <key>teamID</key><string>TEAM_ID_PLACEHOLDER</string>
  <key>stripSwiftSymbols</key><true/>
  <key>compileBitcode</key><false/>
</dict></plist>
PLIST
/usr/libexec/PlistBuddy -c "Set :teamID ${DEVELOPMENT_TEAM}" "$PROJECT_DIR/build/ExportOptions.plist"
xcodebuild -exportArchive \
  -archivePath "$PROJECT_DIR/build/CRAnalyzer.xcarchive" \
  -exportOptionsPlist "$PROJECT_DIR/build/ExportOptions.plist" \
  -exportPath "$PROJECT_DIR/build/export"

echo "IPA: $PROJECT_DIR/build/export/CRAnalyzer.ipa"
