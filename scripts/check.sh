#!/usr/bin/env bash
# Homebrew's own style check and audit of the casks here. Each is checked, also after one that failed.
#
# usage: scripts/check.sh [CASK...]    without CASK: every cask
set -euo pipefail

if [ $# -eq 0 ]; then
  for file in Casks/*.rb; do
    set -- "$@" "$(basename "$file" .rb)"
  done
fi

tap="$(brew --repository local/check)"
if [ ! -d "$tap" ]; then
  brew tap-new --no-git local/check
  brew trust local/check
fi
mkdir -p "$tap/Casks"
failed=""
for name in "$@"; do
  cp "Casks/$name.rb" "$tap/Casks/"
  cask="local/check/$name"
  { brew style --cask "$cask" && brew audit --cask --online "$cask"; } || failed="$failed $name"
done
[ -z "$failed" ] || { echo "failed the checks:$failed" >&2; exit 1; }
