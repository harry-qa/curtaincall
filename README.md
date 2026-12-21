# 커튼콜

맥 기본 화면 공유로 이 맥북에 접속하면 화면 밝기를 0으로 내리고, 접속이 끊기면 원래 밝기로 돌려놓는 메뉴 막대 앱이에요.

macOS 14 이상, Apple 칩·Intel 맥 모두에서 돌아가요.

소개 페이지: https://harry-qa.github.io/curtaincall/ (커튼이 닫히는 모습을 직접 눌러 볼 수 있어요)

## 설치
### 방법 1: 내려받은 앱 쓰기
1. [릴리스](https://github.com/harry-qa/curtaincall/releases/latest)에서 `CurtainCall-1.1.2.dmg`를 받아 열고, **커튼콜**을 **응용 프로그램** 폴더 바로가기로 끌어다 놓아요. (zip 파일도 있어요.)
2. 처음 열면 "확인되지 않은 개발자" 경고가 떠요. 애플 개발자 서명을 받지 않은 앱이라서 그래요.
3. **시스템 설정 → 개인정보 보호 및 보안**으로 가서 맨 아래 **그래도 열기**를 눌러요. 처음 한 번만 하면 돼요.
   - 터미널로 하려면: `xattr -dr com.apple.quarantine /Applications/커튼콜.app`

### 방법 2: 소스로 직접 설치하기 (경고 없음)
1. Xcode 명령어 도구가 없으면 먼저 설치해요: `xcode-select --install`
2. 저장소를 받아 설치 스크립트를 실행해요.
   ```
   git clone https://github.com/harry-qa/curtaincall.git
   cd curtaincall
   ./install.sh
   ```
   다시 실행하면 새 버전으로 바뀌어요.

## 쓰는 법
- 메뉴 막대의 커튼 아이콘을 누르면 창이 나와요. 바깥을 누르거나 Esc를 누르면 닫혀요. 아이콘이 안 보이면 응용 프로그램에서 **커튼콜**을 다시 열어 주세요.
- 처음 열면 **로그인 시 자동 실행**이 꺼져 있어요. Mac에 로그인할 때 커튼콜이 함께 시작되게 하려면 창에서 켜 주세요.
- 화면이 어두워진 동안에는 메뉴 막대 아이콘이 닫힌 커튼으로 바뀌어요.
- **최근 접속**을 누르면 최근 3번의 접속 시각과 이용 시간이 펼쳐져요.
- 오른쪽 위 **⋯** 메뉴에서 버전을 보고 커튼콜을 끌 수 있어요.
- **3초 미리보기**를 누르면 실제로 화면이 3초 동안 어두워졌다가 돌아와요.
- 커튼콜은 하나만 켜져요. 켜져 있는데 또 열면 새로 켜지지 않고 이미 켜진 커튼콜의 창이 나와요.

## 제거
- 방법 2로 설치했다면: `./uninstall.sh`
- 방법 1로 설치했다면: 창에서 **로그인 시 자동 실행**을 끄고 **⋯ → 커튼콜 종료**를 누른 뒤, 앱을 휴지통으로 옮겨요.

## 동작
- 화면 공유로 접속해 있는 동안 macOS가 거는 "원격 사용자 접속 중" 표시를 1초마다 확인해요. 두 번 연속 보이면 접속, 네 번 연속 안 보이면 끊김으로 봐요.
- 어두워지는 데는 1~3초, 돌아오는 데는 3~4초쯤 걸려요.
- 접속하고 10초 안에 밝아지거나, 그 뒤라도 자동 밝기가 5% 이하로 슬쩍 올리면 다시 내려요. 그보다 많이 올리면 직접 올린 걸로 보고 접속 중에는 그대로 둬요.
- 접속이 끊기면 원래 밝기로 돌아와요. 원래보다 더 밝게 올려 둔 경우만 그대로 둬요.
- 원래 밝기를 파일에 적어 둬서, 앱이 중간에 꺼져도 다시 켜질 때 복구해요.

## 알아 두세요
- 화면을 **잠그는 기능이 아니에요.** 옆 사람이 키보드를 만지거나 밝기를 올릴 수 있어요.
- 맥 기본 화면 공유로 들어올 때만 동작해요. TeamViewer, AnyDesk, 크롬 원격 데스크톱 등은 감지하지 못해요.
- 맥북 내장 화면만 조절해요. 외장 모니터는 그대로예요.
- 다른 Mac에서 화면 공유 **고성능** 모드로 들어오면 macOS가 내장 화면을 직접 꺼요. 이때는 커튼콜이 없어도 화면이 가려지고, 창에는 "macOS가 내장 화면을 꺼 뒀어요"라고 나와요. 접속이 끝나면 커튼콜이 원래 밝기로 맞춰 놓아요. 폰·태블릿·다른 PC에서 들어오거나 **표준** 모드로 들어올 때는 커튼콜이 어둡게 해요.
- 접속 여부는 Mac 전체 기준으로 봐요. 다른 사용자 계정으로 화면 공유가 들어와도 지금 로그인한 화면이 어두워져요.
- 로그인하기 전 화면에서는 동작하지 않아요.
- 폰 인터넷이 갑자기 끊기는 경우처럼 정상적으로 끊지 못하면, macOS가 끊김을 알아챌 때까지 더 오래 어두울 수 있어요.
- 끊고 3초 안에 다시 접속하면 이어진 접속으로 봐요. 그 전에 밝기를 직접 올렸다면 다시 어두워지지 않아요.
- 접속 중에 덮개를 닫고 앱까지 종료했다면, 덮개를 연 뒤 앱을 다시 켜야 밝기가 돌아와요. 고성능 모드로 접속한 동안 앱을 종료했을 때도 같아요.
- 비밀번호를 넣기 전이라도 연결만 되면 어두워져요.
- macOS 내부 기능으로 밝기를 바꾸기 때문에 큰 업데이트 뒤에 안 될 수 있어요.

## 개발
- `Sources/Core.swift` 판단 로직, `System.swift` 밝기·접속 확인, `AppModel.swift` 상태
- `Sources/PanelView.swift` 창 화면, `Stage.swift` 커튼 무대, `Theme.swift` 색·그림·아이콘
- 디자인: `DesignAssets/`에 디자인 가이드의 앱 아이콘(`Icons`), 무대 그림(`Stage`), 화면 아이콘(`UI`)이 있어요. 빌드할 때 그대로 앱에 넣어요.
  - `UI`의 아이콘은 SVG 원본을 PDF로 바꿔 넣어요. SVG를 고쳤다면 `swiftc Tools/uiicons/main.swift -o /tmp/uiicons && /tmp/uiicons DesignAssets/UI`로 PDF를 다시 만들어 주세요.
- `./build.sh <폴더>`: 그 폴더에 커튼콜.app만 만들기 (설치는 안 함)
- `./dmg.sh <폴더>`: 배포용 DMG와 zip 만들기
  - 그냥 실행하면 임시 서명만 해요. 받는 사람은 처음 열 때 "확인되지 않은 개발자" 경고를 보게 돼요.
  - 애플 공증을 받아 경고 없이 열리게 하려면 (Apple Developer Program 가입 필요):
    1. **Developer ID Application** 인증서를 만들어 키체인에 넣어요. Xcode의 **설정 → 계정 → 인증서 관리 → + → Developer ID Application**에서 만들 수 있어요. 이름은 `security find-identity -v -p codesigning`으로 볼 수 있고, 괄호 안 글자가 팀 ID예요.
    2. 공증용 계정 정보를 키체인에 한 번 저장해요. 암호는 [appleid.apple.com](https://appleid.apple.com)에서 만든 앱 암호를 물어볼 때 넣어요. (앱 암호는 2단계 인증을 켠 계정에서만 만들 수 있어요.)
       `xcrun notarytool store-credentials curtaincall --apple-id <애플 계정> --team-id <팀 ID>`
    3. 인증서 이름과 저장한 이름을 주고 실행해요. 보통 몇 분이면 끝나지만 처음에는 더 오래 걸릴 수 있어요.
       `CODESIGN_IDENTITY="Developer ID Application: <이름> (<팀 ID>)" NOTARY_PROFILE=curtaincall ./dmg.sh <폴더>`
  - 공증이나 확인이 중간에 실패하면 `<폴더>`에는 아무 파일도 새로 생기지 않아요.
  - `CODESIGN_IDENTITY`만 주면 서명만 하고 공증은 받지 않아요. 이때도 받는 사람에게는 경고가 떠요.
  - `./build.sh`와 `./install.sh`도 `CODESIGN_IDENTITY`를 주면 그 인증서로 서명해요.
- `./test.sh`: 밝기 판단과 창 상태 판단 시험 (실제 화면은 안 건드려요)
- `Tools/shots`: 상태별 화면을 그림으로 저장 (실제 밝기는 안 건드려요)
  - `swiftc Sources/*.swift Tools/shots/main.swift -Xlinker -sectcreate -Xlinker __TEXT -Xlinker __info_plist -Xlinker Info.plist -o /tmp/shots && /tmp/shots DesignAssets <저장 폴더>`
  - 이름을 하나 더 주면 그 상태만 찍어요. `anim`을 주면 커튼이 닫히고 열리는 모습을 시간대별로 찍어요.
  - 바탕화면 뒤에 창을 띄워 화면 캡처로 찍어서, 터미널에 화면 기록 권한이 있어야 해요.
- `site/`: 소개 페이지 (Astro). 앱의 무대 그림과 실제 앱 화면을 써요.
  - 미리 보기: `cd site && npm install && npm run dev` 후 http://localhost:4321/curtaincall/
  - 버전 숫자는 `Info.plist`에서 읽어요. 앱 화면 그림(`site/public/shots/`)은 `Tools/shots`로 찍어 webp로 바꿔 넣어요.
  - `main`에 `site/`가 바뀌어 올라가면 `.github/workflows/pages.yml`이 GitHub Pages에 올려요. (저장소 Settings → Pages → Source를 **GitHub Actions**로 한 번 바꿔 둬야 해요.)
- 상태 보기: `/Applications/커튼콜.app/Contents/MacOS/CurtainCall --status`
- 기록 보기: `log show --last 1h --predicate 'subsystem == "local.curtaincall"'`

## 라이선스
[커튼콜 무료 이용 약관](LICENSE)을 따라요. 오픈소스 라이선스가 아니에요.
- 누구나 무료로 받아 쓸 수 있어요. 회사 맥에서 업무용으로 써도 돼요. 공식 릴리스 파일을 그대로 다른 사람에게 전해도 돼요.
- 소스는 읽고 자기 맥에 직접 빌드해 쓸 수 있어요. 하지만 고친 버전을 배포하거나, 팔거나, 코드를 다른 소프트웨어에 가져다 쓰면 안 돼요.
