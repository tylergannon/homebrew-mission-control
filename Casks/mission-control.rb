cask "mission-control" do
  version "0.1.9"
  sha256 "60744e4779585602b338bc4f25adc7b6e0cf3a03867942b39b4bfd211005cd41"

  url "https://github.com/tylergannon/homebrew-mission-control/releases/download/v#{version}/Mission-Control-#{version}-macos-arm64.dmg"
  name "Mission Control"
  desc "Menu bar launcher for project promises and validation"
  homepage "https://github.com/tylergannon/homebrew-mission-control"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "Mission Control.app"
  binary "#{appdir}/Mission Control.app/Contents/MacOS/mctl"
end
