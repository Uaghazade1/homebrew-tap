#!/bin/bash
# Checks the cask as Homebrew would, then installs and uninstalls it.
set -euo pipefail
export HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_FROM_API=1 HOMEBREW_NO_ANALYTICS=1
brew tap-new ci/test --no-git >/dev/null
tap=$(brew --repository ci/test)
mkdir -p "$tap/Casks"
cp Casks/gotemail.rb "$tap/Casks/"
brew trust --cask ci/test/gotemail
brew style --cask ci/test/gotemail
brew audit --cask --online --strict ci/test/gotemail
brew install --cask ci/test/gotemail
test -d /Applications/GotEmail.app
codesign --verify --deep --strict /Applications/GotEmail.app
spctl --assess --type execute /Applications/GotEmail.app
# The command line, once the cask links it (1.7.0 on).
if grep -q 'target: "gotemail"' Casks/gotemail.rb; then
  gotemail --version | grep -q '^gotemail '
  gotemail help | grep -q 'gotemail search'
fi
brew uninstall --cask ci/test/gotemail
test ! -e /Applications/GotEmail.app
