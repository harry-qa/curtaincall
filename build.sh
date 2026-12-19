#!/bin/bash
# 커튼콜.app을 만든다. 사용법: ./build.sh <만들 폴더>
# Apple 칩·Intel 맥 모두에서 돌아가고, macOS 14 이상에서 실행된다.
# CODESIGN_IDENTITY에 "Developer ID Application: 이름 (팀 ID)"를 주면 그 인증서로 서명한다. 없으면 임시 서명.
set -euo pipefail
cd "$(dirname "$0")"
OUT="${1:?만들 폴더를 적어 주세요}"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
B="$OUT/커튼콜.app/Contents"; rm -rf "$OUT/커튼콜.app"; mkdir -p "$B/MacOS" "$B/Resources"

for a in arm64 x86_64; do
  swiftc -O -target "$a-apple-macos14.0" Sources/*.swift App/main.swift -o "$T/CurtainCall-$a"
done
lipo -create "$T"/CurtainCall-* -output "$B/MacOS/CurtainCall"
# 디자인 가이드의 아이콘과 그림을 그대로 넣는다 (DesignAssets).
cp DesignAssets/Icons/CurtainCall.icns "$B/Resources/AppIcon.icns"
cp DesignAssets/Icons/*.png "$B/Resources/"
cp DesignAssets/Stage/*.png "$B/Resources/"
cp DesignAssets/UI/*.pdf "$B/Resources/"
cp Info.plist "$B/Info.plist"
if [ -n "${CODESIGN_IDENTITY:-}" ]; then
  # 애플 공증을 받으려면 보안 런타임(--options runtime)과 서명 시각(--timestamp)이 있어야 한다.
  # 서명하지 못하면 서명 없는 앱을 남기지 않는다.
  codesign --force --options runtime --timestamp --sign "$CODESIGN_IDENTITY" "$OUT/커튼콜.app" || { rm -rf "$OUT/커튼콜.app"; exit 1; }
else
  codesign --force --sign - "$OUT/커튼콜.app"
fi
