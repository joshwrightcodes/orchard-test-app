#!/usr/bin/env bash
# T-101 peer: a second machine of the fleet. It publishes its address for the probe job, answers
# on port 22 if the VM image runs SSH, and waits until the probe job says it is done.
set -euo pipefail
address="$(ipconfig getifaddr en0)"
echo "peer address: $address"
buildkite-agent meta-data set t101-peer "$address"
for _ in $(seq 1 180); do
	if buildkite-agent meta-data exists t101-done; then
		echo "the probe job is done"
		exit 0
	fi
	sleep 5
done
echo "the probe job did not finish within 15 minutes" >&2
exit 1
