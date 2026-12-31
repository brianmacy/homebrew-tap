#!/usr/bin/env bash
# Point a cask at its app's latest GitHub release.
#
# usage: scripts/bump.sh CASK
#
# The release's DMG is downloaded and has to pass every check before it is
# written into Casks/CASK.rb: built by the app's own release workflow from
# this tag (attestation), GitHub's digest, and our Developer ID with Apple's
# notarization on the image and on the app in it. Needs macOS, jq and gh,
# signed in (GH_TOKEN in CI).
set -euo pipefail

cask="${1:?usage: scripts/bump.sh CASK}"
repo="brianmacy/${cask}"
file="Casks/${cask}.rb"
team="YRJ3RU94RD"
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

# Both go into Ruby code that Homebrew runs, and git allows quotes and #{} in a tag.
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+(,[0-9]+)?$ ]] || { echo "unexpected version in $tag, $asset" >&2; exit 1; }

current="$(sed -n 's/^  version "\(.*\)"$/\1/p' "$file")"
if [ "$current" = "$version" ]; then
  echo "$cask is already at $version"
  exit 0
fi
# An older release marked as the latest passes every check below too.
if [ "$(printf '%s\n' "$current" "$version" | sort -V | tail -n 1)" != "$version" ]; then
  echo "$cask is at $current: not going back to $version" >&2
  exit 1
fi

work="$(mktemp -d)"
mounted=""
detach() {
  # Gatekeeper may still be reading the image: then only -force detaches it.
  [ -z "$mounted" ] || hdiutil detach -quiet "$work/image" || hdiutil detach -quiet -force "$work/image"
  mounted=""
}
clean_up() {
  detach
  rm -rf "$work"
}
trap clean_up EXIT
gh release download "$tag" -R "$repo" -p "$asset" -D "$work"
gh attestation verify "$work/$asset" --repo "$repo" \
  --cert-identity "https://github.com/$repo/.github/workflows/release.yml@refs/tags/$tag" \
  --source-ref "refs/tags/$tag" >/dev/null
sha="$(shasum -a 256 "$work/$asset" | cut -d' ' -f1)"
if [ "sha256:$sha" != "$digest" ]; then
  echo "$asset: digest $digest does not match sha256:$sha" >&2
  exit 1
fi

ours="anchor apple generic and certificate leaf[field.1.2.840.113635.100.6.1.13] and certificate leaf[subject.OU] = $team"
codesign --verify --strict -R="$ours" "$work/$asset"
spctl --assess --type open --context context:primary-signature "$work/$asset"
xcrun stapler validate -q "$work/$asset"
mkdir "$work/image"
hdiutil attach -quiet -readonly -nobrowse -mountpoint "$work/image" "$work/$asset"
mounted=yes
app="$work/image/$(sed -n 's/^  app "\(.*\)"$/\1/p' "$file")"
codesign --verify --strict --deep -R="$ours" "$app"
spctl --assess --type execute "$app"
# Before the cask is changed, so that nothing can fail afterwards.
detach

sed -i.bak \
  -e "s/^  version \".*\"$/  version \"${version}\"/" \
  -e "s/^  sha256 \".*\"$/  sha256 \"${sha}\"/" \
  "$file"
rm "$file.bak"
echo "$cask: $current -> $version"
