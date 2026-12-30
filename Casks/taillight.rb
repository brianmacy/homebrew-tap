cask "taillight" do
  version "0.1.9,268"
  sha256 "2c6957b2e3b8b232cd39247c9faf6f0f2cd83ceccabc403a48057813f0dd08f0"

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
