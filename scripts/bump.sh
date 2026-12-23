#!/usr/bin/env bash
# Point a cask at its app's latest GitHub release.
#
# usage: scripts/bump.sh CASK
#
# The release's DMG is downloaded, checked against the build attestation
# from the app's own release workflow and against GitHub's digest, and only
# then written into Casks/CASK.rb. Needs gh, signed in (GH_TOKEN in CI).
set -euo pipefail

cask="${1:?usage: scripts/bump.sh CASK}"
repo="brianmacy/${cask}"
file="Casks/${cask}.rb"
[ -f "$file" ] || { echo "no cask $file" >&2; exit 1; }

release="$(gh release view -R "$repo" --json tagName,assets)"
tag="$(jq -r .tagName <<<"$release")"
asset="$(jq -r '[.assets[] | select(.name | endswith(".dmg"))] | if length == 1 then .[0].name else error("expected one DMG") end' <<<"$release")"
digest="$(jq -r --arg a "$asset" '.assets[] | select(.name == $a) | .digest' <<<"$release")"
semver="${tag#v}"

# Taillight's DMG carries the build number: Taillight-0.1.6-164.dmg.
case "$asset" in
  *-"$semver"-*.dmg)
    build="${asset##*-}"
    build="${build%.dmg}"
    version="${semver},${build}"
    ;;
  *-"$semver".dmg) version="$semver" ;;
  *) echo "unexpected asset name $asset for $tag" >&2; exit 1 ;;
esac

current="$(sed -n 's/^  version "\(.*\)"$/\1/p' "$file")"
if [ "$current" = "$version" ]; then
  echo "$cask is already at $version"
  exit 0
fi

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
gh release download "$tag" -R "$repo" -p "$asset" -D "$work"
gh attestation verify "$work/$asset" --repo "$repo" >/dev/null
sha="$(shasum -a 256 "$work/$asset" | cut -d' ' -f1)"
if [ "$digest" != "null" ] && [ "sha256:$sha" != "$digest" ]; then
  echo "$asset: digest $digest does not match sha256:$sha" >&2
  exit 1
fi

sed -i.bak \
  -e "s/^  version \".*\"$/  version \"${version}\"/" \
  -e "s/^  sha256 \".*\"$/  sha256 \"${sha}\"/" \
  "$file"
rm "$file.bak"
echo "$cask: $current -> $version"
