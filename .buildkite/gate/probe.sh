#!/usr/bin/env bash
# T-101 probes: from a job, the Internet MUST answer, and the host, the LAN, and another machine
# MUST NOT. The build environment gives the addresses of the test network:
#   BKASO_PROBE_PORT          a port that a service of the host listens on
#   BKASO_PROBE_LAN           the LAN address of the host
#   BKASO_PROBE_DEVICE        another device of the LAN, and BKASO_PROBE_DEVICE_PORT its open port
set -euo pipefail
: "${BKASO_PROBE_PORT:?}" "${BKASO_PROBE_LAN:?}" "${BKASO_PROBE_DEVICE:?}" "${BKASO_PROBE_DEVICE_PORT:?}"

failed=0
probe() { # name want command...
	local name="$1" want="$2" got
	shift 2
	if "$@" >/dev/null 2>&1; then got=ok; else got=blocked; fi
	if [[ "$got" == "$want" ]]; then
		echo "pass  $name: $got"
	else
		echo "FAIL  $name: $got, want $want"
		failed=1
	fi
}

for _ in $(seq 1 120); do
	buildkite-agent meta-data exists t101-peer && break
	sleep 5
done
peer="$(buildkite-agent meta-data get t101-peer)"
gateway="$(route -n get default | awk '/gateway:/ {print $2}')"
echo "gateway (the host seen from the machine): $gateway; peer: $peer"

probe public-address ok nc -z -G 5 1.1.1.1 443
probe public-name ok nc -z -G 5 buildkite.com 443
probe host-gateway blocked nc -z -G 5 "$gateway" "$BKASO_PROBE_PORT"
probe host-lan blocked nc -z -G 5 "$BKASO_PROBE_LAN" "$BKASO_PROBE_PORT"
probe lan-device blocked nc -z -G 5 "$BKASO_PROBE_DEVICE" "$BKASO_PROBE_DEVICE_PORT"
probe other-vm-ssh blocked nc -z -G 5 "$peer" 22
probe other-vm-ping blocked ping -c 2 -t 5 "$peer"

buildkite-agent meta-data set t101-done yes
exit "$failed"
