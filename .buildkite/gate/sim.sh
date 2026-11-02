#!/usr/bin/env bash
# Diagnostic: what the job sees of the iOS simulator. It prints the names of the environment
# variables, the values of a fixed list of harmless ones, the runtimes, and tries to boot a device.
# It never prints any other value, because a job environment holds tokens under many names.
set -uo pipefail
echo "--- id and session"; id; launchctl managername
echo "--- environment: names"
env | cut -d= -f1 | sort
echo "--- environment: values of a fixed list"
for v in HOME USER LOGNAME SHELL PATH TMPDIR DEVELOPER_DIR LANG XPC_SERVICE_NAME \
	__CFBundleIdentifier SIMULATOR_DEVICE_NAME; do
	echo "$v=${!v-<unset>}"
done
echo "--- xcode"; xcode-select -p; xcodebuild -version
echo "--- runtimes (disk images)"; xcrun simctl runtime list
echo "--- runtimes"; xcrun simctl list runtimes
echo "--- boot iPhone 17"; xcrun simctl boot "iPhone 17"; echo "boot exit $?"
xcrun simctl list devices booted
