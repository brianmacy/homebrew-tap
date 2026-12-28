cask "porthole" do
  version "0.1.11"
  sha256 "829d8fb87dd9f44c59e0965fbda106e59f8222d4e4dd2f4846a38fcc08eed16e"

  url "https://github.com/brianmacy/porthole/releases/download/v#{version}/Porthole-#{version}.dmg"
  name "Porthole"
  desc "Remote desktop for your own Macs over your tailnet"
  homepage "https://github.com/brianmacy/porthole"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :tahoe

  app "Porthole.app"

  uninstall quit: "io.github.brianmacy.porthole"

  zap trash: [
    "~/Library/Application Support/Porthole",
    "~/Library/Caches/Porthole",
    "~/Library/Preferences/io.github.brianmacy.porthole.plist",
  ]

  caveats <<~EOS
    To make this Mac a host, open Porthole and set it up in its settings.
    Removing the cask leaves a host's service in place; to remove it, run
      sudo "#{appdir}/Porthole.app/Contents/Resources/host/uninstall.sh"
    before uninstalling.
  EOS
end
