#!/usr/bin/env bash
# Builds the app and runs the unit and UI tests on an iOS simulator. Then it exports the screenshots of the UI test,
# also when a test fails. CI and local work use this script.
# Env: SIMULATOR (device name, default "iPhone 17"), IOS_VERSION (default 27.2).
# Output: build/TestResults.xcresult and build/screenshots/*.png.
set -euo pipefail
cd "$(dirname "$0")/.."

destination="platform=iOS Simulator,name=${SIMULATOR:-iPhone 17},OS=${IOS_VERSION:-27.2}"
rm -rf build/TestResults.xcresult build/screenshots
mkdir -p build

status=0
xcodebuild test \
  -project OrchardTestApp.xcodeproj \
  -scheme OrchardTestApp \
  -destination "$destination" \
  -derivedDataPath build/DerivedData \
  -resultBundlePath build/TestResults.xcresult \
  -quiet || status=$?

if [ -d build/TestResults.xcresult ]; then
  scripts/export-screenshots.sh build/TestResults.xcresult build/screenshots
fi
exit "$status"
