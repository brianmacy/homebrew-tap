cask "taillight" do
  version "0.1.13,307"
  sha256 "49ad35e5cb861f0bd79424a291f9e820e7b9b0a8ac81e5619719d74e59265250"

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
