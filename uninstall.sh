#!/bin/bash
# 끄고 지운다. 어두운 상태였다면 원래 밝기로 되돌린 뒤에만 지운다.
set -euo pipefail
APP="/Applications/커튼콜.app"
pkill -TERM -x CurtainCall || true
for _ in $(seq 20); do pgrep -x CurtainCall >/dev/null || break; sleep 0.5; done
if pgrep -x CurtainCall >/dev/null; then echo "커튼콜이 꺼지지 않아 중단했어요"; exit 1; fi
if [ -d "$APP" ]; then
  if ! "$APP/Contents/MacOS/CurtainCall" --restore; then
    echo "원래 밝기로 되돌리지 못해 중단했어요. 맥북 화면을 연 뒤 다시 실행해 주세요."; exit 1
  fi
  "$APP/Contents/MacOS/CurtainCall" --unregister
  rm -rf "$APP"
fi
rm -rf "$HOME/Library/Application Support/CurtainCall"
defaults delete local.curtaincall 2>/dev/null || true
echo "제거 완료"
