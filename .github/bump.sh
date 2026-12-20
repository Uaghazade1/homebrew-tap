#!/bin/bash
# Moves the cask to the newest release in GotEmail's update feed, with that disk
# image's checksum. Changes nothing when the cask is already there.
set -euo pipefail
cask=Casks/gotemail.rb
feed=https://gotemail.net/appcast.xml
latest=$(curl -fsSL "$feed" | python3 -c '
import re, sys
versions = re.findall(r"<sparkle:shortVersionString>\s*([0-9][0-9.]*)\s*<", sys.stdin.read())
print(max(versions, key=lambda v: tuple(int(p) for p in v.split("."))))
')
current=$(sed -n 's/^  version "\(.*\)"$/\1/p' "$cask")
newer=$(python3 -c 'import sys; a, b = (tuple(int(p) for p in v.split(".")) for v in sys.argv[1:]); print(int(a > b))' "$latest" "$current")
if [ "$newer" != 1 ]; then
  echo "gotemail $current is the newest"
  exit 0
fi
url="https://gotemail.net/download/GotEmail-$latest.dmg"
sha=$(curl -fsSL "$url" | shasum -a 256 | cut -d' ' -f1)
sed -i.bak -e "s/^  version \".*\"$/  version \"$latest\"/" -e "s/^  sha256 \".*\"$/  sha256 \"$sha\"/" "$cask"
rm "$cask.bak"
echo "gotemail $current -> $latest ($sha)"
