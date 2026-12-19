#!/bin/bash
# 배포용 DMG와 zip을 만든다. 사용법: ./dmg.sh <만들 폴더>
#   → <폴더>/CurtainCall-<버전>.dmg, <폴더>/CurtainCall-<버전>.zip
# DMG를 열면 커튼콜.app과 응용 프로그램 폴더 바로가기가 보여서 끌어다 놓으면 설치된다.
#
# 서명과 공증 (둘 다 없으면 지금처럼 임시 서명만 한다)
#   CODESIGN_IDENTITY  "Developer ID Application: 이름 (팀 ID)". 이 인증서로 앱과 DMG에 서명한다.
#   NOTARY_PROFILE     `xcrun notarytool store-credentials`로 키체인에 저장해 둔 이름.
#                      있으면 애플 공증을 받고 확인 표시를 앱과 DMG에 붙인다. (몇 분 걸리고 인터넷이 필요하다.)
# 계정 암호는 키체인에만 두고 이 스크립트나 저장소에는 적지 않는다.
set -euo pipefail
cd "$(dirname "$0")"
OUT="${1:?만들 폴더를 적어 주세요}"
ID="${CODESIGN_IDENTITY:-}"; PROFILE="${NOTARY_PROFILE:-}"
if [ -n "$PROFILE" ] && [ -z "$ID" ]; then
  echo "공증을 받으려면 CODESIGN_IDENTITY(Developer ID 인증서 이름)도 함께 주세요." >&2; exit 1
fi
V=$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' Info.plist)
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT

# 애플에 보내 검사받는다. 통과하지 못하면 애플이 준 답을 보여 주고 멈춘다.
notarize() {
  local out
  echo "애플 공증을 받는 중이에요 (몇 분 걸려요): $(basename "$1")" >&2
  if ! out=$(xcrun notarytool submit "$1" --keychain-profile "$PROFILE" --wait 2>&1) || ! grep -q "status: Accepted" <<<"$out"; then
    echo "$out" >&2
    echo "공증을 통과하지 못했어요. 위에 id가 있으면 자세한 이유를 볼 수 있어요: xcrun notarytool log <id> --keychain-profile $PROFILE" >&2
    exit 1
  fi
}

# 확인 표시를 붙인다. 공증 직후에는 표시가 아직 준비되지 않았을 수 있어 몇 번 다시 해 본다.
staple() {
  local n
  for n in 1 2 3; do
    if xcrun stapler staple "$1" >&2; then return 0; fi
    [ "$n" = 3 ] || sleep 15
  done
  echo "확인 표시를 붙이지 못했어요: $(basename "$1")" >&2
  exit 1
}

# 다 만들고 확인까지 끝난 뒤에만 <폴더>로 옮긴다. 중간에 멈추면 완성본처럼 보이는 파일을 남기지 않는다.
mkdir "$T/stage" "$T/out"
./build.sh "$T/stage"
APP="$T/stage/커튼콜.app"
if [ -n "$PROFILE" ]; then
  # 앱에 확인 표시를 붙여 두면 인터넷이 없어도 처음부터 경고 없이 열린다.
  ditto -c -k --keepParent "$APP" "$T/notarize.zip"
  notarize "$T/notarize.zip"
  staple "$APP"
  # macOS가 실제로 경고 없이 열어 주는지 확인한다.
  spctl --assess --type execute -v "$APP" >&2 || { echo "공증은 받았는데 macOS가 앱을 경고 없이 열어 주지 않아요." >&2; exit 1; }
fi

ZIP="$T/out/CurtainCall-$V.zip"
ditto -c -k --keepParent "$APP" "$ZIP"

ln -s /Applications "$T/stage/응용 프로그램"
DMG="$T/out/CurtainCall-$V.dmg"
hdiutil create -volname "커튼콜 $V" -srcfolder "$T/stage" -fs HFS+ -format UDZO -ov "$DMG" >/dev/null
if [ -n "$ID" ]; then codesign --force --timestamp --sign "$ID" "$DMG"; else codesign --force --sign - "$DMG"; fi
if [ -n "$PROFILE" ]; then
  notarize "$DMG"
  staple "$DMG"
  spctl --assess --type open --context context:primary-signature -v "$DMG" >&2 || { echo "공증은 받았는데 macOS가 DMG를 경고 없이 열어 주지 않아요." >&2; exit 1; }
  echo "공증 완료" >&2
elif [ -n "$ID" ]; then
  echo "서명만 했고 공증은 받지 않았어요. 받는 사람에게는 여전히 경고가 떠요. (NOTARY_PROFILE을 주면 공증까지 해요.)" >&2
fi

mkdir -p "$OUT"
mv -f "$DMG" "$ZIP" "$OUT/"
echo "$OUT/CurtainCall-$V.dmg"
echo "$OUT/CurtainCall-$V.zip"
