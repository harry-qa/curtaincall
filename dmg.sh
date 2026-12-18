#!/bin/bash
# 배포용 DMG를 만든다. 사용법: ./dmg.sh <만들 폴더>  → <폴더>/CurtainCall-<버전>.dmg
# 열면 커튼콜.app과 응용 프로그램 폴더 바로가기가 보여서 끌어다 놓으면 설치된다.
set -euo pipefail
cd "$(dirname "$0")"
OUT="${1:?만들 폴더를 적어 주세요}"; mkdir -p "$OUT"
V=$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' Info.plist)
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir "$T/stage"
./build.sh "$T/stage"
ln -s /Applications "$T/stage/응용 프로그램"
DMG="$OUT/CurtainCall-$V.dmg"; rm -f "$DMG"
hdiutil create -volname "커튼콜 $V" -srcfolder "$T/stage" -fs HFS+ -format UDZO -ov "$DMG" >/dev/null
codesign --force --sign - "$DMG"
echo "$DMG"
