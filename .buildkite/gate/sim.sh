#!/usr/bin/env bash
# Diagnostic: what the job sees of the iOS simulator. It prints the environment (names only for
# anything that looks secret), the runtimes, and tries to boot a device.
set -uo pipefail
echo "--- id and session"; id; launchctl managername
echo "--- environment"
env | sort | sed -E 's/^([^=]*(TOKEN|SECRET|PASSWORD|KEY)[^=]*)=.*/\1=<hidden>/'
echo "--- xcode"; xcode-select -p; xcodebuild -version
echo "--- runtimes (disk images)"; xcrun simctl runtime list
echo "--- runtimes"; xcrun simctl list runtimes
echo "--- boot iPhone 17"; xcrun simctl boot "iPhone 17"; echo "boot exit $?"
xcrun simctl list devices booted
