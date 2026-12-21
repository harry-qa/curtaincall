---
name: 커튼콜 (CurtainCall)
description: 원격으로 들어가면 맥북 화면에 커튼을 치는 메뉴 막대 앱의 한국어 소개 페이지
colors:
  night: "#1d1d2e"
  night-deep: "#161626"
  stage: "#19194c"
  panel: "#262639"
  ink: "#f7f6ff"
  dim: "#b9b9ca"
  tint: "#c0b7ff"
  control: "#8573ff"
  control-press: "#6f5cf0"
  ready: "#47dcaa"
  sun: "#ffdc99"
  line: "rgb(238 234 255 / 0.114)"
  card: "rgb(255 255 255 / 0.047)"
  chip: "rgb(255 255 255 / 0.07)"
typography:
  display:
    fontFamily: "'Gowun Batang', 'Apple Myungjo', serif"
    fontSize: "clamp(38px, 4vw, 56px)"
    fontWeight: 700
    lineHeight: 1.25
    letterSpacing: "-0.02em"
  headline:
    fontFamily: "'Gowun Batang', 'Apple Myungjo', serif"
    fontSize: "clamp(30px, 3.2vw, 42px)"
    fontWeight: 700
    lineHeight: 1.3
    letterSpacing: "-0.015em"
  script-line:
    fontFamily: "'Gowun Batang', 'Apple Myungjo', serif"
    fontSize: "clamp(22px, 2.4vw, 32px)"
    fontWeight: 700
    lineHeight: 1.55
  lead:
    fontFamily: "'Pretendard Variable', Pretendard, -apple-system, 'Apple SD Gothic Neo', sans-serif"
    fontSize: "19px"
    fontWeight: 400
    lineHeight: 1.75
  body:
    fontFamily: "'Pretendard Variable', Pretendard, -apple-system, 'Apple SD Gothic Neo', sans-serif"
    fontSize: "17px"
    fontWeight: 400
    lineHeight: 1.7
  title:
    fontFamily: "'Pretendard Variable', Pretendard, -apple-system, 'Apple SD Gothic Neo', sans-serif"
    fontSize: "19px"
    fontWeight: 800
    lineHeight: 1.6
  label:
    fontFamily: "'Pretendard Variable', Pretendard, -apple-system, 'Apple SD Gothic Neo', sans-serif"
    fontSize: "14px"
    fontWeight: 600
    lineHeight: 1.6
  mono:
    fontFamily: "ui-monospace, 'SF Mono', Menlo, monospace"
    fontSize: "0.88em"
rounded:
  xs: "6px"
  sm: "10px"
  button: "14px"
  card: "16px"
  panel: "24px"
  stage: "26px"
  stage-mobile: "18px"
  round: "50%"
spacing:
  gutter: "24px"
  column-gap: "48px"
  section: "120px"
  section-short: "96px"
  section-mobile: "80px"
  container: "1200px"
components:
  button-primary:
    backgroundColor: "{colors.control}"
    textColor: "#ffffff"
    typography: "{typography.title}"
    rounded: "{rounded.button}"
    padding: "0 30px"
    height: "56px"
  button-primary-hover:
    backgroundColor: "#937fff"
    textColor: "#ffffff"
  button-primary-active:
    backgroundColor: "{colors.control-press}"
  button-demo:
    backgroundColor: "transparent"
    textColor: "{colors.tint}"
    rounded: "{rounded.button}"
    height: "52px"
    width: "100%"
  app-panel:
    backgroundColor: "{colors.panel}"
    textColor: "{colors.ink}"
    rounded: "{rounded.panel}"
    padding: "16px 18px 6px"
  note-card:
    backgroundColor: "{colors.card}"
    textColor: "{colors.dim}"
    rounded: "{rounded.card}"
    padding: "18px 20px"
  step-number:
    backgroundColor: "{colors.tint}"
    textColor: "{colors.night}"
    rounded: "{rounded.round}"
    size: "40px"
---

# Design System: 커튼콜 (CurtainCall)

## Overview

**Creative North Star: "막이 내린 밤의 무대"**

이 사이트는 새 세계를 만들지 않고 macOS 앱의 세계를 그대로 빌려 와요. 색은 `Sources/Theme.swift` Palette의 어두운 쪽, 무대 그림은 `Sources/Stage.swift`와 `DesignAssets/Stage/`의 노을 호수(Horizon), 보라 벨벳 커튼(Drape), 닫히면 뜨는 달(Moonlight), 필름 결(Grain)이에요. 앱이 바뀌면 사이트가 따라가고, 그 반대는 없어요.

화면은 어두운 밤 하나에 보라 빛이 오른쪽 위에서 은은하게 번지는(`radial-gradient`, control 16%) 단일 바탕이에요. 그 위에 넓은 무대와 앱 창을 그대로 옮긴 패널이 놓이고, 제목은 고운바탕의 붓 맛, 본문은 Pretendard로 조용하게 읽혀요. 구역은 얇은 밝은 선(line) 하나로만 나눠요.

말투는 해요체, 쉬운 말이에요. 줄바꿈은 문장·구절 단위로만 일어나야 하고, 이건 장식이 아니라 이 시스템의 타이포그래피 규칙이에요.

**Key Characteristics:**
- 앱 Palette 어두운 쪽을 그대로 쓰는 밤 배경, 보라 강조 하나
- 고운바탕 700 제목 + Pretendard 본문
- 앱 무대·앱 창을 그대로 옮긴 시그니처 시연
- 구절 단위 줄바꿈(`.ph`, `.nw`, `keep-all`, `text-wrap: pretty`)
- 그림은 앱의 기존 그림과 실제 앱 화면 캡처만

## Colors

밤하늘 같은 남보라 어둠 위에 라벤더 강조 하나, 신호용 초록 하나만 있는 팔레트예요. 모든 값은 앱 Palette 어두운 쪽과 같아요.

### Primary
- **커튼 보라 (Curtain Violet)** (control): 주 버튼 배경, 스위치 켜짐, 글자 선택·커서 색. 한 화면에 주 버튼은 하나씩만 둬요.
- **눌린 커튼 보라** (control-press): 주 버튼을 누른 순간에만.
- **라벤더 빛 (Lavender Glow)** (tint): 링크, 초점 테두리, 시연 버튼 글자·테두리, 숫자 강조(`1초마다` 같은 사실 항목, 장 번호), 설치 단계 번호 원 배경.

### Secondary
- **대기 초록 (Ready Green)** (ready): 상태 점이 "접속 대기 중"일 때만. 장식으로 쓰지 않아요.
- **촛불 노랑 (Candle Sun)** (sun): 터미널 명령 글자에만.

### Neutral
- **밤 (Night)** (night): 페이지 바탕, `theme-color`.
- **깊은 밤** (night-deep): 터미널 명령 상자 안쪽.
- **무대 남색** (stage): 무대 그림 뒤 바탕.
- **창 회색 남** (panel): 앱 창 패널(실제 값은 96% 불투명).
- **잉크** (ink): 본문·제목 글자.
- **흐린 잉크** (dim): 설명·보조 글, 메타 정보, 바닥글.
- **선** (line): 구역 구분선, 카드·목록 테두리.
- **카드 / 칩** (card, chip): 앱과 같은 반투명 흰 겹. 메모 상자, 목록, 코드 배경.

### Named Rules
**The Borrowed Palette Rule.** 새 색을 만들지 않아요. 필요한 색은 먼저 `Sources/Theme.swift` Palette 어두운 쪽에서 찾고, 거기 없으면 앱에도 없는 색이에요.

**The Large-Text Contrast Rule.** 흰 글자 + control 배경의 대비는 약 3.6:1이라 큰 글씨 기준만 통과해요. 그래서 주 버튼 글자는 반드시 19px 굵게(700) 이상이에요. 작은 글씨를 control 위에 올리지 않아요.

## Typography

**Display Font:** Gowun Batang 700 (Apple Myungjo, serif)
**Body Font:** Pretendard Variable (Pretendard, -apple-system, Apple SD Gothic Neo, sans-serif)
**Label/Mono Font:** ui-monospace, SF Mono, Menlo (파일 이름·명령에만)

**Character:** 무대 막처럼 차분한 바탕체 제목과, 앱 설명서처럼 담백한 고딕 본문의 짝이에요. 고운바탕은 700 한 굵기만 불러와요.

### Hierarchy
- **Display** (700, `clamp(38px, 4vw, 56px)`, 1.25): 첫 화면 제목 하나.
- **Headline** (700, `clamp(30px, 3.2vw, 42px)`, 1.3): 구역 제목. 마무리 제목만 `clamp(34px, 4vw, 52px)`.
- **Script line** (700, `clamp(22px, 2.4vw, 32px)`, 1.55): "이럴 때 필요해요"의 장면 문장. 마지막 장면만 흰색.
- **Lead** (400, 19px / 모바일 17px, 1.75): 첫 화면 설명, 최대 30em.
- **Body** (400, 17px / 모바일 16px, 1.7).
- **Title** (600~800, 19px): 설치 단계 제목(600), 알아 두세요 항목(800).
- **Label** (14px, 600): 장 번호, 메타, 그림 설명. 13px은 그림 아래 각주와 시연 안내에만.

### Named Rules
**The Phrase Break Rule.** 한국어 글은 문장·구절 경계에서만 줄이 바뀌어야 해요. 구절은 inline-block `.ph` 묶음으로 감싸고(필요하면 겹쳐서 위계를 줘요), 굵은 말+조사와 코드는 `.nw`/`white-space: nowrap`으로 붙여요. 바탕에는 `word-break: keep-all`, 문단에는 `text-wrap: pretty`, 제목에는 `text-wrap: balance`. 글을 바꾸면 320/360/390/768/1024/1440px에서 줄바꿈을 직접 확인해요.

**The 해요체 Rule.** 모든 문구는 해요체예요. 합니다체로 바꾸지 않아요. 예외는 앱 문구를 그대로 옮긴 곳뿐이에요(시연 창의 "…0%로 낮춥니다." 같은 앱 상태 문장).

## Layout

가운데 정렬 컨테이너 하나(`min(1200px, 100% - 48px)`)에 모든 구역을 올려요. 첫 화면은 11:13 두 칸(왼쪽 제목·받기, 오른쪽 무대·창·시연 버튼), "어떻게 동작하나요"는 5:7 두 칸, 설치 단계와 알아 두세요는 같은 너비 두 칸이에요.

구역 위아래 여백은 120px(짧은 쪽 96px)이고, 구역 사이는 1px line으로만 나눠요. 카드 그리드 대신 목록·정의 목록·번호 목록을 써요.

중단점은 두 개예요. 1080px 이하에서 두 칸 구성이 한 칸으로, 720px 이하에서 본문 16px, 구역 여백 80px, 단계·주의 목록 한 칸, 시연은 무대 → 시연 버튼 → 안내 → 창 순서로 바뀌어 폰 첫 화면 안에 시연 버튼이 들어와요.

## Elevation & Depth

평평한 밤 위에 "무대 위 물건"만 떠 있는 구성이에요. 그림자는 무대, 앱 창, 주 버튼, 실제 앱 캡처에만 있고, 나머지 면은 반투명 흰 겹(card, chip)과 line 테두리로 깊이를 표현해요. 시연 창은 무대 아래쪽에 64px 겹쳐 올라가 앱 창이 무대 앞에 선 느낌을 줘요(모바일에서는 겹치지 않아요).

### Shadow Vocabulary
- **무대 그림자** (`0 40px 80px -40px rgb(0 0 0 / 0.7), 0 0 0 1px rgb(255 255 255 / 0.06)`): 무대 하나에만.
- **창 그림자** (`0 24px 48px -20px rgb(0 0 0 / 0.75)`): 앱 창 패널.
- **보라 빛 그림자** (`0 10px 28px -12px rgb(133 115 255 / 0.9)`): 주 버튼.
- **캡처 그림자** (`drop-shadow(0 18px 30px rgb(0 0 0 / 0.45))`): 실제 앱 화면 캡처.

### Named Rules
**The Only-Props-Float Rule.** 그림자는 무대·앱 창·주 버튼·앱 캡처처럼 "무대 위 물건"에만 줘요. 글 상자와 목록은 평평하게 둬요.

## Shapes

부드럽게 둥근 모서리가 앱 창과 같은 언어예요. 무대 26px(모바일 18px), 앱 창 24px, 메모·터미널 16px, 버튼 14px, 터미널 명령 상자 10px, 코드·초점 테두리 6px. 상태 점, 단계 번호, 더보기 버튼은 완전한 원이에요. 밝기 말풍선은 높이의 절반을 반지름으로 써서 알약 모양이에요.

테두리는 1px line(카드·목록), 앱 창은 1px 16% 흰 테두리, 시연 버튼만 1.5px 라벤더 55% 테두리예요. 커튼 가장자리는 앱의 `DrapeEdge` 점 목록을 그대로 쓴 clip 다각형이고, 이 곡선을 바꾸거나 다시 그리지 않아요.

## Components

### Buttons
- **Shape:** 둥근 모서리 (14px), 높이 56px.
- **Primary:** control 배경, 흰 글자 19px 700, 좌우 30px, 보라 빛 그림자. "macOS용 받기" 전용이고 첫 화면과 마무리에만 있어요.
- **Hover / Active:** 조금 밝은 보라(#937fff)로 바뀌며 1px 올라가고, 누르면 control-press로 내려앉아요. 160ms `cubic-bezier(0.2, 0.78, 0.2, 1)`.
- **Focus:** 모든 요소 공통 2px tint 테두리, 3px 띄움, 6px 둥근 모서리.
- **Demo (보조):** 배경 없이 라벤더 글자와 1.5px 테두리, 높이 52px, 16px 글자, 칸 너비 가득. 커튼이 닫힌 상태에선 흰 글자·흰 30% 테두리로 바뀌고, 움직이는 중엔 `aria-disabled`로 70% 흐려져요.

### Cards / Containers
- **메모 상자 / 터미널:** card 바탕, 1px line 테두리, 16px 모서리, 안쪽 18~20px. 그림자 없음.
- **목록 줄:** 앱 창 안 설정 목록처럼 card 바탕에 줄마다 line 구분, 한 줄 최소 46px.

### Navigation
- 머리: 왼쪽에 앱 아이콘(36px) + "커튼콜" 18px 700, 오른쪽에 15px 500 dim 링크 두 개(설치 방법, GitHub). 마우스를 올리면 ink로 밝아져요. 모바일에선 14px, 간격 16px.

### 앱 무대 (Signature)
앱의 무대를 같은 그림·같은 곡선으로 옮긴 322:129 무대예요. 무대 남색 위에 Horizon, 좌우 Drape(앱 `DrapeEdge`로 자른 모양), Moonlight, 6% Grain을 차례로 겹쳐요. 오른쪽 위에는 흐린 유리 밝기 말풍선(앱 `bubble` 색 55%, 흰 19% 테두리, 8px blur, 숫자는 tabular).

움직임은 앱과 같아요. "폰으로 접속해 보기"를 누르면 1.2초 감지 뒤 커튼이 920ms `cubic-bezier(0.2, 0.78, 0.2, 1)`로 닫히고, 밝기 숫자가 68%에서 0%로 내려가며, 달은 380ms 늦게 550ms에 걸쳐 떠올라요(사라질 땐 180ms). 다시 누르면 원래대로 돌아가요. 움직임 줄이기 설정에서는 커튼과 달 모두 바로 바뀌어요.

### 앱 창 패널 (Signature)
앱 메뉴 막대 창을 옮긴 패널이에요. panel 96% 바탕, 24px 모서리, 머리줄(아이콘 + 굵은 이름 + 원형 더보기), 상태 줄(20px 800, 상태 점, 접속 시간), 설명(14px dim), 스위치 목록. 상태 점은 대기 중엔 ready, 감지·접속 중엔 tint이고 300ms로 바뀌어요. 문구는 앱 문구 그대로예요.

### 설치 단계 / 장면 목록
- **설치 단계:** 40px tint 원 안에 고운바탕 번호(night 글자), 단계마다 위쪽 line.
- **장면 목록:** 각 장면 앞에 tint 14px 600 "1장·2장·3장" 순번. 무대 비유의 순서 표시이고, 다른 구역 제목 위 꾸밈 라벨로 가져가지 않아요.

## Do's and Don'ts

### Do:
- **Do** 색·그림·움직임을 앱(`Sources/Theme.swift`, `Sources/Stage.swift`, `DesignAssets/`)에서 그대로 가져와요.
- **Do** 그림은 앱의 기존 그림과 `Tools/shots`로 찍은 실제 앱 화면만 써요. 예시 데이터가 들어 있으면 그림 설명에 밝혀요.
- **Do** 한국어 글은 `.ph` 구절 묶음, `.nw` 붙임, `keep-all`, `text-wrap: pretty`로 구절 단위 줄바꿈을 지키고 320/360/390/768/1024/1440px에서 확인해요.
- **Do** 주 버튼 글자는 19px 700 이상으로 둬요(흰 글자 / control 대비 큰 글씨 기준).
- **Do** 움직임 줄이기 설정에서는 커튼·달·부드러운 스크롤을 모두 즉시로 바꿔요.

### Don't:
- **Don't** 문구를 합니다체로 바꾸지 마세요. 앱 문구를 그대로 인용한 곳만 예외예요.
- **Don't** 생성한 그림, 만든 맥북 사진, 꾸민 설치 화면 캡처를 넣지 마세요.
- **Don't** 단어 중간이나 굵은 말과 조사 사이에서 줄이 바뀌게 두지 마세요.
- **Don't** 커튼 곡선(`DrapeEdge`)과 시간(920ms, 달 380ms 지연)을 앱과 다르게 바꾸지 마세요.
- **Don't** Palette에 없는 새 강조색을 들이지 마세요.
