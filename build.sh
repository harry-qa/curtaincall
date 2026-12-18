#!/bin/bash
# 커튼콜.app을 만든다. 사용법: ./build.sh <만들 폴더>
# Apple 칩·Intel 맥 모두에서 돌아가고, macOS 14 이상에서 실행된다.
set -euo pipefail
cd "$(dirname "$0")"
OUT="${1:?만들 폴더를 적어 주세요}"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
B="$OUT/커튼콜.app/Contents"; rm -rf "$OUT/커튼콜.app"; mkdir -p "$B/MacOS" "$B/Resources" "$T/i.iconset"

for a in arm64 x86_64; do
  swiftc -O -target "$a-apple-macos14.0" Sources/*.swift App/main.swift -o "$T/CurtainCall-$a"
done
lipo -create "$T"/CurtainCall-* -output "$B/MacOS/CurtainCall"
swiftc Sources/Stage.swift Tools/icon/main.swift -o "$T/icon" && "$T/icon" "$T/icon.png"
for s in 16 32 128 256 512; do
  sips -z $s $s "$T/icon.png" --out "$T/i.iconset/icon_${s}x${s}.png" >/dev/null
  sips -z $((s*2)) $((s*2)) "$T/icon.png" --out "$T/i.iconset/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns "$T/i.iconset" -o "$B/Resources/AppIcon.icns"
cp Info.plist "$B/Info.plist"
codesign --force --sign - "$OUT/커튼콜.app"
