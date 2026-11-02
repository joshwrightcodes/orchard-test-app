#!/usr/bin/env bash
# T-104 and T-105: a job that runs long enough for a restart of the controller or of Orchard, or a
# change of the cluster agent token, to happen while it runs. It prints a line each minute, so the
# job log shows that the job kept running.
set -euo pipefail
seconds="${LONG_SECONDS:-900}"
echo "machine $(hostname), job ${BUILDKITE_JOB_ID}, running for ${seconds}s"
end=$((SECONDS + seconds))
while ((SECONDS < end)); do
	echo "$(date -u +%H:%M:%S) still running"
	sleep 60
done
echo "done"
