# GotEmail for Homebrew

[GotEmail](https://gotemail.net) is a native mail app for the Mac.

```sh
brew install --cask uaghazade1/tap/gotemail
```

From 1.7.0 the cask also links `gotemail`, GotEmail's command line (`gotemail search "invoice"`, `gotemail read`, `reply`, `archive`; `gotemail help` lists them). Turn it on in GotEmail → Settings → MCP.

GotEmail updates itself. The cask here follows each release on its own: every three hours a check reads the app's update feed, and a new version is installed and uninstalled on a Mac before the cask changes.
