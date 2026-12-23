# Homebrew tap

Casks for [Taillight](https://github.com/brianmacy/taillight) and [Porthole](https://github.com/brianmacy/porthole), for
Apple Silicon Macs with macOS 26 or newer.

```bash
brew tap brianmacy/tap
brew trust brianmacy/tap
brew install --cask brianmacy/tap/taillight
brew install --cask brianmacy/tap/porthole
```

Homebrew loads a tap's casks only once you trust it, which is what `brew trust` does. Both install the same notarized Developer ID builds as the GitHub releases, and both update themselves, so the casks set
`auto_updates`. After installing Taillight, open it and choose *Install* in its menu to approve the tunnel.

## How the casks stay current

Every six hours, [bump](.github/workflows/bump.yml) runs [scripts/bump.sh](scripts/bump.sh) for each cask. It finds the app's
latest release, downloads the DMG, and checks it against the build attestation from the app's own release workflow and
against GitHub's digest. Only then does it write the new version and SHA-256 into the cask and commit. You can also run it
from the Actions tab.

[check](.github/workflows/check.yml) runs `brew style` and `brew audit` on every change.
