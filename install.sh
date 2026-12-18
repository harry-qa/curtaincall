#!/bin/bash
# 커튼콜.app을 만들어 응용 프로그램 폴더에 설치하고 실행한다. 다시 실행하면 새 버전으로 바뀐다.
set -euo pipefail
cd "$(dirname "$0")"
APP="/Applications/커튼콜.app"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
./build.sh "$T"

# 켜져 있으면 정상 종료시켜 밝기를 되돌린 뒤 바꾼다.
pkill -TERM -x CurtainCall || true
for _ in $(seq 20); do pgrep -x CurtainCall >/dev/null || break; sleep 0.5; done
if pgrep -x CurtainCall >/dev/null; then echo "커튼콜이 꺼지지 않아 중단했어요"; exit 1; fi
rm -rf "$APP"
mv "$T/커튼콜.app" "$APP"
open "$APP"
echo "설치 완료: $APP"
