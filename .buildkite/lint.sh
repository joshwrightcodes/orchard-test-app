#!/usr/bin/env bash
# Checks the format of the Swift code on a Buildkite hosted Linux agent with SwiftFormat from mise.lock.
# The hosted image has mise. If an image has no mise, the script installs a pinned mise. The version and its checksum
# come from the SHASUMS256.txt of the mise release. Update both together.
set -euo pipefail
mise_version=2026.10.24
mise_sha256=be97dbac1c0b1fe08bd8c0cf01690f4273ea9aa02ad766b98d4e20c43eb9059d

if ! command -v mise >/dev/null 2>&1; then
  bin=$(mktemp -d)
  echo "--- :mise: Install mise ${mise_version}"
  curl -fsSL --retry 3 -o "${bin}/mise" \
    "https://github.com/jdx/mise/releases/download/v${mise_version}/mise-v${mise_version}-linux-x64"
  echo "${mise_sha256}  ${bin}/mise" | sha256sum --check --strict
  chmod +x "${bin}/mise"
  export PATH="${bin}:${PATH}"
fi

echo "--- :github: Request a GitHub token"
# mise verifies the GitHub artifact attestation of SwiftFormat through the GitHub API. Without a token, GitHub
# rate-limits the shared IP of the hosted agents. Buildkite gives the job a token for this repository that is valid
# for one hour; .github/workflows/buildkite-token.yml limits it to contents: read. The redactor hides it in the log.
body=$(jq -n --arg repo "$BUILDKITE_REPO" \
  '{repo_url: $repo, workflow: "buildkite-token.yml", permissions: {contents: "read"}}')
response=$(curl --fail-with-body --silent --show-error --retry 3 \
  -K <(printf 'header = "Authorization: Token %s"\n' "$BUILDKITE_AGENT_ACCESS_TOKEN") \
  -H "Content-Type: application/json" --data "$body" \
  "${BUILDKITE_AGENT_ENDPOINT}/jobs/${BUILDKITE_JOB_ID}/github_workflow_access_token")
printf '%s' "$response" | buildkite-agent redactor add --format json
GITHUB_TOKEN=$(jq --exit-status --raw-output '.token' <<<"$response")
export GITHUB_TOKEN
unset response

echo "--- :swift: Install SwiftFormat"
mise install github:nicklockwood/SwiftFormat
echo "+++ :swift: Lint"
mise run lint
