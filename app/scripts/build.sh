#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

swift build -c release --product ScrollTune
bin="$(swift build -c release --show-bin-path)"
app="$PWD/dist/ScrollTune.app"
mkdir -p "$app/Contents/"{MacOS,Resources}
install -m 755 "$bin/ScrollTune" "$app/Contents/MacOS/ScrollTune"
install -m 644 Resources/Info.plist "$app/Contents/Info.plist"
install -m 644 ../LICENSE "$app/Contents/Resources/LICENSE"
plutil -lint "$app/Contents/Info.plist"
swift scripts/Icon.swift .build/ScrollTune.iconset
iconutil -c icns .build/ScrollTune.iconset -o "$app/Contents/Resources/ScrollTune.icns"
codesign --force --sign "${SIGN_IDENTITY:--}" --identifier com.hiumonday.ScrollTune "$app"
codesign --verify --strict "$app"
echo "Built $app"
