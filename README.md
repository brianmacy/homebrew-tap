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
latest release, downloads the DMG, and checks that:

- the app's own release workflow built it from the release's tag (build attestation);
- it matches GitHub's digest;
- the image and the app in it are signed with our Developer ID and notarized by Apple.

Only then does it write the new version and SHA-256 into the cask. The commit follows once `brew style` and `brew audit`
([scripts/check.sh](scripts/check.sh)) pass, so a bad cask never reaches `main`. The job that
commits has not opened any download: it takes only each cask's name, version and SHA-256 from the job that did, and
[scripts/set-version.sh](scripts/set-version.sh) refuses anything else. You can also run it from the Actions tab.

[check](.github/workflows/check.yml) runs `brew style` and `brew audit` on every change.
