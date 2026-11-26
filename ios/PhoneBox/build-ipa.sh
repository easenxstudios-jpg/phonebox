#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

if ! command -v xcodegen >/dev/null 2>&1; then
  echo "error: xcodegen is required (brew install xcodegen)" >&2
  exit 1
fi

xcodegen generate

xcodebuild \
  -project PhoneBox.xcodeproj \
  -scheme PhoneBox \
  -configuration Release \
  -sdk iphoneos \
  -destination 'generic/platform=iOS' \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  build

app="build/Build/Products/Release-iphoneos/PhoneBox.app"
if [ ! -f "$app/PhoneBox" ] || [ ! -f "$app/www/index.html" ]; then
  echo "error: expected device app bundle missing at $app" >&2
  exit 1
fi

rm -rf build/ipa
mkdir -p build/ipa/Payload
cp -R "$app" build/ipa/Payload/PhoneBox.app
(cd build/ipa && ditto -c -k --sequesterRsrc --keepParent Payload ../PhoneBox-ios-unsigned.ipa)

echo "Built: $(pwd)/build/PhoneBox-ios-unsigned.ipa"
