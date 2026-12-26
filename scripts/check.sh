#!/usr/bin/env bash
# Homebrew's own style check and audit of every cask here.
#
# usage: scripts/check.sh
set -euo pipefail

brew tap-new --no-git local/check
mkdir -p "$(brew --repository local/check)/Casks"
cp Casks/*.rb "$(brew --repository local/check)/Casks/"
brew trust local/check
brew style --cask local/check/taillight local/check/porthole
for cask in Casks/*.rb; do
  brew audit --cask --online "local/check/$(basename "$cask" .rb)"
done
