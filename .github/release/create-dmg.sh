#!/bin/bash
set -euo pipefail

app=${1:?Usage: create-dmg.sh NanoMD.app output.dmg}
image=${2:?Usage: create-dmg.sh NanoMD.app output.dmg}
staging=$(mktemp -d "$(dirname "$image")/dmg-root.XXXXXX")
trap 'rm -rf "$staging"' EXIT

ditto "$app" "$staging/NanoMD.app"
ln -s /Applications "$staging/Applications"
# The Finder icon view places the app on the left and the drop target on the right.
cp "$(dirname "$0")/FinderLayout" "$staging/.DS_Store"
chmod 755 "$staging"
hdiutil create -fs HFS+ -format UDZO -volname nano.md -srcfolder "$staging" "$image"
