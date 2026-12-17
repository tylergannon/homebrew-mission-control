cask "mission-control" do
  version "0.1.10"
  sha256 "9f2fa27f6b50cf4e467c7388377b634bfa6b426f22d2a5dc395a1d66e572093e"

  url "https://github.com/tylergannon/homebrew-mission-control/releases/download/v#{version}/Mission-Control-#{version}-macos-arm64.dmg"
  name "Mission Control"
  desc "Menu bar launcher for project promises and validation"
  homepage "https://github.com/tylergannon/homebrew-mission-control"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "Mission Control.app"
  binary "#{appdir}/Mission Control.app/Contents/MacOS/mctl"
end
