#!/usr/bin/env bash
# Usage: export-screenshots.sh <result bundle> <output dir>
# Exports the image attachments of a test result bundle as <attachment name>.png. The UI test names each screenshot,
# for example 01-before-tap. xcresulttool writes a manifest.json that maps each exported file to its suggested name,
# <name>_<index>_<UUID>.<ext>; the script keeps <name>.<ext>.
set -euo pipefail
bundle=${1:?result bundle}
out=${2:?output dir}

raw=$(mktemp -d)
trap 'rm -rf "$raw"' EXIT
xcrun xcresulttool export attachments --path "$bundle" --output-path "$raw" >/dev/null

mkdir -p "$out"
count=0
while IFS=$'\t' read -r file suggested; do
  name=$(sed -E 's/_[0-9]+_[0-9A-Fa-f-]{36}(\.[A-Za-z0-9]+)$/\1/' <<<"$suggested")
  cp "$raw/$file" "$out/$name"
  count=$((count + 1))
done < <(jq -r '.[].attachments[] | select(.exportedFileName | test("\\.(png|jpe?g|heic)$"; "i"))
                | [.exportedFileName, .suggestedHumanReadableName] | @tsv' "$raw/manifest.json")

echo "Exported ${count} screenshot(s) to ${out}."
