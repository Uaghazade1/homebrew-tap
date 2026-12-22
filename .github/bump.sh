#!/bin/bash
# Moves the cask to the newest release in GotEmail's update feed, with that disk
# image's checksum. Changes nothing when the cask is already there.
#
# With --check it only looks: exit 3 when a newer release is out, 0 when the cask is
# the newest, and nothing is downloaded or changed. The workflow asks this on a Linux
# runner, and takes a macOS one only when there is a release to test (GitHub had no
# macOS runner to give for 15 minutes on 2026-12-21, and that run failed with
# nothing to do).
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
if [ "${1:-}" = "--check" ]; then
  echo "gotemail $current -> $latest is out"
  exit 3
fi
url="https://gotemail.net/download/GotEmail-$latest.dmg"
sha=$(curl -fsSL "$url" | shasum -a 256 | cut -d' ' -f1)
sed -i.bak -e "s/^  version \".*\"$/  version \"$latest\"/" -e "s/^  sha256 \".*\"$/  sha256 \"$sha\"/" "$cask"
rm "$cask.bak"
# From 1.7.0 the app is also the command line: the cask links `gotemail` to it.
cli=$(python3 -c 'import sys; print(int(tuple(int(p) for p in sys.argv[1].split(".")) >= (1, 7, 0)))' "$latest")
if [ "$cli" = 1 ] && ! grep -q 'target: "gotemail"' "$cask"; then
  python3 - "$cask" <<'PY'
import sys
path = sys.argv[1]
text = open(path).read()
line = '  app "GotEmail.app"\n'
assert line in text
text = text.replace(line, line + '  binary "#{appdir}/GotEmail.app/Contents/MacOS/GotEmail", target: "gotemail"\n', 1)
open(path, "w").write(text)
PY
  echo "gotemail's command line linked"
fi
echo "gotemail $current -> $latest ($sha)"
