---
version: 1
slug: "site-src-pages-index-astro"
primary_target: "site/src/pages/index.astro"
related_targets: []
---

# 커튼콜 소개 페이지 (site/src/pages/index.astro)

Scope: 한국어 소개 랜딩 페이지 한 장, GitHub Pages(harry-qa.github.io/curtaincall). Mode: Persuade.
Audience: 커뮤니티 링크로 처음 들어온 맥 사용자. Action: macOS용 받기(최신 릴리스 DMG). Proof: 페이지 위에서 직접 커튼을 닫아 보는 시연, 실제 앱 화면 캡처, 실제 동작 수치(1초마다 확인, 1~3초 안에 0%, 끊기면 원래 밝기). Constraints: 잠금처럼 보이게 쓰지 않기, 공증 안 된 앱의 설치 번거로움을 숨기지 않기, 후기·다운로드 수 같은 없는 근거 만들지 않기.
Chosen: "직접 닫아 보기" 구성(해리 선택 2026-12-21).

## Direction contract
THESIS: 설명보다 먼저 직접 겪게 한다. 첫 화면의 무대에서 방문자가 "폰으로 접속해 보기"를 누르면 커튼이 실제로 닫히고 밝기가 0%로 떨어진다. 헤드라인+스크린샷+기능 카드 세 개라는 앱 소개 페이지의 기본형을 거부한다.
OWN-WORLD: 앱의 무대 그대로. 밤 배경 #1D1D2E, 노을 호수(Horizon), 보라 벨벳 커튼(Drape), 닫히면 달(Moonlight), 필름 결(Grain). 강조색 #8573FF/#C0B7FF, 대기 초록 #47DCAA. 제목은 고운바탕, 본문은 Pretendard. 둥근 24px 창, 얇은 밝은 테두리.
STORY: 무슨 앱인지(원격 접속하면 맥북 화면에 커튼) → 직접 닫아 보며 납득 → 받기. 아래로: 이럴 때 필요해요, 어떻게 동작하나요(실제 앱 화면), 설치(그래도 열기까지 정직하게), 알아 두세요, GitHub.
FIRST VIEWPORT: 왼쪽에 큰 제목 "원격으로 들어가면, 맥북 화면에 커튼을."과 설명, 그 아래 주 버튼 "macOS용 받기"와 무료·버전 정보. 오른쪽에 넓은 무대(앱 무대를 크게), 그 아래에 앱 상태 창, 그 아래 "폰으로 접속해 보기" 보조 버튼. 받기 버튼이 주, 시연 버튼은 테두리만.
FORM: 직접 닫아 보기, 내 목록 2위, seed:c6964935bc97667e. 시그니처: 시연 버튼으로 앱과 같은 곡선(커튼 가장자리)·같은 시간(0.92초)으로 커튼이 닫히고, 밝기 68%→0% 숫자가 내려가며, 달이 0.38초 늦게 뜬다. 다시 누르면 원래대로.
FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance
