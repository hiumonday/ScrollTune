#!/bin/bash
# Run on macOS with Swift 6 Command Line Tools. No app launches or event taps.
set -euo pipefail
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
commit=07a61a0ddc73f37ff2e14a10afe4cec50f69184d
for f in ScrollInterceptor.swift Options.swift; do
    curl --retry 2 -fsSL "https://raw.githubusercontent.com/ther0n/UnnaturalScrollWheels/$commit/UnnaturalScrollWheels/$f" -o "$tmp/$f"
done
(cd "$tmp"; shasum -a 256 -c <<'SUMS'
2966963a262d84affbc2ac3d0f8b106004d0bbd01d99fe46c57e973a3292ddf3  ScrollInterceptor.swift
7350e9573107f72d80a1c6a28b31e0b1fd96e0fe61a87767df184944b9f5e4fe  Options.swift
SUMS
)
# Keep the upstream initial values. Skip UserDefaults persistence so repeated
# trials never read or alter personal preferences. Extract only scroll handling.
{
    sed '/^    init() {/,$d' "$tmp/Options.swift"
    echo '}'
    echo '@inline(never) func upstream(_ event: CGEvent) {'
    sed -n '49,79p' "$tmp/ScrollInterceptor.swift"
    echo '}'
} > "$tmp/Upstream.swift"
engine=../Sources/ScrollCore/ScrollEngine.swift
if [[ -f ScrollEngine.swift ]]; then engine=ScrollEngine.swift; fi
shasum -a 256 "$engine"
sw_vers -productVersion
sysctl -n machdep.cpu.brand_string
swiftc --version
swiftc -O -whole-module-optimization "$engine" "$tmp/Upstream.swift" main.swift -o "$tmp/replay"
"$tmp/replay"
