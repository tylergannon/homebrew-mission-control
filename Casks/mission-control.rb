cask "mission-control" do
  version "0.1.3"
  sha256 "aad3d1057482158822e5a1abb4f60d15c5e97bbc7eb6e10493d393228969b3a0"

  url "https://github.com/tylergannon/homebrew-mission-control/releases/download/v#{version}/Mission-Control-#{version}-macos-arm64.dmg"
  name "Mission Control"
  desc "Menu bar launcher for project promises and validation"
  homepage "https://github.com/tylergannon/homebrew-mission-control"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "Mission Control.app"
  binary "#{appdir}/Mission Control.app/Contents/MacOS/mission-control"
end
