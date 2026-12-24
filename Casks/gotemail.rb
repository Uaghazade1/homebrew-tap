cask "gotemail" do
  version "1.7.5"
  sha256 "ee103a9aaa01bd7b4df94724c32f15e96e5bacbd4875f5c709f7c4f056d65347"

  url "https://gotemail.net/download/GotEmail-#{version}.dmg"
  name "GotEmail"
  desc "Email client with a smart inbox, calendar and private AI"
  homepage "https://gotemail.net/"

  livecheck do
    url "https://gotemail.net/appcast.xml"
    strategy :sparkle, &:short_version
  end

  auto_updates true
  depends_on macos: :sequoia

  app "GotEmail.app"
  binary "#{appdir}/GotEmail.app/Contents/MacOS/GotEmail", target: "gotemail"

  zap trash: [
    "~/Library/Application Support/com.voprex.gotemail",
    "~/Library/Caches/com.voprex.gotemail",
    "~/Library/Containers/com.voprex.gotemail.share",
    "~/Library/Containers/com.voprex.gotemail.widgets",
    "~/Library/Group Containers/RQBC2CSG5T.com.voprex.gotemail",
    "~/Library/HTTPStorages/com.voprex.gotemail",
    "~/Library/HTTPStorages/com.voprex.gotemail.binarycookies",
    "~/Library/Preferences/com.voprex.gotemail.plist",
    "~/Library/WebKit/com.voprex.gotemail",
  ]
end
