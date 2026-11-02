#!/usr/bin/env bash
# T-100 variant: boot the simulator with simctl and wait for it, then run the app's tests, so
# xcodebuild finds a booted device instead of booting one itself.
set -euo pipefail
device="${SIMULATOR:-iPhone 17}"
xcrun simctl boot "$device" || true
xcrun simctl bootstatus "$device" -b
exec scripts/test.sh
