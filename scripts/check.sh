#!/usr/bin/env bash
# Homebrew's own style check and audit of every cask here.
#
# usage: scripts/check.sh
set -euo pipefail

brew tap-new --no-git local/check
mkdir -p "$(brew --repository local/check)/Casks"
cp Casks/*.rb "$(brew --repository local/check)/Casks/"
brew trust local/check
for file in Casks/*.rb; do
  cask="local/check/$(basename "$file" .rb)"
  brew style --cask "$cask"
  brew audit --cask --online "$cask"
done
