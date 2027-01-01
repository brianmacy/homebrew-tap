#!/usr/bin/env bash
# Write a version and its digest into a cask, and nothing else.
#
# usage: scripts/set-version.sh CASK VERSION SHA256
#
# Homebrew runs the cask as Ruby code, so all three have to look exactly as
# expected, whoever passes them on.
set -euo pipefail

usage="usage: scripts/set-version.sh CASK VERSION SHA256"
cask="${1:?$usage}"
version="${2:?$usage}"
sha="${3:?$usage}"
file="Casks/${cask}.rb"

[[ "$cask" =~ ^[a-z0-9-]+$ && -f "$file" ]] || { echo "no cask $(printf %q "$cask")" >&2; exit 1; }
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+(,[0-9]+)?$ ]] || { echo "$cask: unexpected version $(printf %q "$version")" >&2; exit 1; }
[[ "$sha" =~ ^[0-9a-f]{64}$ ]] || { echo "$cask: unexpected digest $(printf %q "$sha")" >&2; exit 1; }

current="$(sed -n 's/^  version "\(.*\)"$/\1/p' "$file")"
# An older release marked as the latest passes every other check.
if [ "$current" = "$version" ] || [ "$(printf '%s\n' "$current" "$version" | sort -V | tail -n 1)" != "$version" ]; then
  echo "$cask is at $current: $version is not newer" >&2
  exit 1
fi

sed -i.bak \
  -e "s/^  version \".*\"$/  version \"${version}\"/" \
  -e "s/^  sha256 \".*\"$/  sha256 \"${sha}\"/" \
  "$file"
rm "$file.bak"
echo "$cask: $current -> $version"
