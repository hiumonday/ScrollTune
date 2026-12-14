#!/bin/bash
# Package an existing build without changing its signature or permissions.
set -euo pipefail
cd "$(dirname "$0")/.."
app=dist/ScrollTune.app
codesign --verify --strict "$app"
version=$(plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist")
arch=$(lipo -archs "$app/Contents/MacOS/ScrollTune" | tr ' ' '-')
file="ScrollTune-$version-$arch.dmg"
mkdir -p .build/installer
if [[ ! -x .build/dmg-venv/bin/dmgbuild ]]; then
    python3 -m venv .build/dmg-venv
    .build/dmg-venv/bin/python -m pip install dmgbuild==1.6.5
fi
swift scripts/dmg/Artwork.swift .build/installer
.build/dmg-venv/bin/dmgbuild -s scripts/dmg/settings.py ScrollTune ".build/installer/$file"
hdiutil verify ".build/installer/$file" >/dev/null
mv ".build/installer/$file" "dist/$file"
echo "Built $PWD/dist/$file"
