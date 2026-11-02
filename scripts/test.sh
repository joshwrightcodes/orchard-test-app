#!/usr/bin/env bash
# Builds the app and runs the unit and UI tests on an iOS simulator. Then it exports the screenshots of the UI test,
# also when a test fails. CI and local work use this script.
# Env: SIMULATOR (device name, default "iPhone 17"), IOS_VERSION (default 27.2).
# Output: build/TestResults.xcresult and build/screenshots/*.png.
set -euo pipefail
cd "$(dirname "$0")/.."

simulator="${SIMULATOR:-iPhone 17}"
ios_version="${IOS_VERSION:-27.2}"
rm -rf build/TestResults.xcresult build/screenshots
mkdir -p build

# Boot the simulator before xcodebuild, and wait until it is ready. In a job of the Orchard VMs,
# xcodebuild cannot boot a cold simulator itself ("Unable to boot device because we cannot determine
# the runtime bundle"), but simctl can, and xcodebuild then uses the booted device. A device that
# already runs is fine.
udid="$(xcrun simctl list devices "iOS ${ios_version}" available |
  sed -n "s/^ *${simulator} (\([0-9A-F-]\{36\}\)) .*/\1/p" | head -n 1)"
if [ -z "$udid" ]; then
  echo "no available ${simulator} simulator for iOS ${ios_version}" >&2
  exit 1
fi
xcrun simctl boot "$udid" 2>/dev/null || true
xcrun simctl bootstatus "$udid" -b
# The destination names the booted device by its identifier, so xcodebuild cannot pick another
# device or runtime of the same name.
destination="platform=iOS Simulator,id=${udid}"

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
