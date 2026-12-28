cask "taillight" do
  version "0.1.8,257"
  sha256 "bb5ef14bcb906ce2b0491c57cad7aa9d6d975129a3bdf1703affbac5e6ee996b"

  url "https://github.com/brianmacy/taillight/releases/download/v#{version.csv.first}/Taillight-#{version.csv.first}-#{version.csv.second}.dmg"
  name "Taillight"
  desc "Menu bar app for Tailscale tailnets, built on tailscale-rs"
  homepage "https://github.com/brianmacy/taillight"

  livecheck do
    url :url
    regex(/^Taillight[._-]v?(\d+(?:\.\d+)+)[._-](\d+)\.dmg$/i)
    strategy :github_latest do |json, regex|
      json["assets"]&.filter_map do |asset|
        match = asset["name"]&.match(regex)
        "#{match[1]},#{match[2]}" if match
      end
    end
  end

  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :tahoe

  app "Taillight.app"

  uninstall quit: "com.brianmacy.taillight"

  zap trash: [
    "~/Library/Application Support/Taillight",
    "~/Library/Caches/Taillight",
    "~/Library/Preferences/com.brianmacy.taillight.plist",
  ]

  caveats <<~EOS
    Open Taillight and choose Install in its menu, then approve the tunnel
    in System Settings. Taillight updates itself.
  EOS
end
