#!/usr/bin/env bash
# Lints the Swift code on a Buildkite hosted Linux agent: installs a pinned mise, then SwiftLint from mise.lock.
# The mise version and its checksum come from the SHASUMS256.txt of the mise release. Update both together.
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

echo "--- :swift: Install SwiftLint"
mise install aqua:realm/SwiftLint
echo "+++ :swift: Lint"
mise run lint
