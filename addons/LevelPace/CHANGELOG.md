# Changelog · 변경 내역

Each version lists English first, then Korean. 버전마다 영어를 먼저, 한국어를 그다음에 적습니다.

## 1.2.1 — 2026-12-28

**English**

- The shared error log now also covers Festa Calendar

**한국어**

- 오류 기록이 페스타 캘린더의 오류도 함께 모아요

## 1.2.0 — 2026-11-25

**English**

- Error log: if one of hyveo's addons hits an error, it is quietly written down instead of being lost. Open it with `/lp errors`, copy it, and post it in a GitHub issue or a CurseForge comment. It holds no character, realm or account names
- The log covers CenterBar, LevelPace and hyveo Addon Center together, whichever of them you open it from

**한국어**

- 오류 기록: hyveo 애드온에서 오류가 나면 사라지지 않고 조용히 적어 둬요. `/lp 오류`(또는 `/lp errors`)로 열어서 복사한 뒤 GitHub 이슈나 CurseForge 댓글에 올려 주세요. 캐릭터·서버·계정 이름은 들어가지 않아요
- 센터바, 레벨페이스, hyveo 애드온 센터의 오류를 한곳에 모아 보여 줘요. 어느 애드온에서 열어도 같은 기록이에요

## 1.1.0 — 2026-11-21

**English**

- Now in 10 languages: English, 한국어, Deutsch, Español (América Latina), Español (España), Français, Português, Русский, 简体中文, 繁體中文
- Uses the language chosen in hyveo Addon Center; without the center it follows your game language
- Text without a translation is shown in English

**한국어**

- 10개 언어 지원: English, 한국어, Deutsch, Español (América Latina), Español (España), Français, Português, Русский, 简体中文, 繁體中文
- hyveo 애드온 센터에서 고른 언어를 따라가요. 센터가 없으면 게임 언어로 나와요
- 번역이 없는 문구는 영어로 보여요

## 1.0.3 — 2026-11-20

**English**

- Added a minimap button: left-click opens the details window, right-click shows or hides the info bar, drag to move it (`/lp minimap` hides the button)

**한국어**

- 미니맵 버튼 추가: 왼쪽 클릭 = 상세 창, 오른쪽 클릭 = 정보 바 보이기/숨기기, 드래그로 위치 이동 (`/lp 미니맵`으로 숨기기)

## 1.0.2 — 2026-11-20

**English**

- Fixed "time to level" suddenly dropping and then climbing back after a quest turn-in or any large one-time XP gain
- Steady XP from kills is measured over the last 10 minutes; large one-time gains such as quest rewards are spread over the last 60 minutes

**한국어**

- 퀘스트를 완료하거나 경험치가 한 번에 크게 들어왔을 때 "레벨업까지" 시간이 갑자기 줄었다가 다시 늘어나던 문제 수정
- 꾸준히 들어오는 사냥 경험치는 최근 10분으로, 퀘스트처럼 한 번에 크게 들어오는 경험치는 최근 60분에 나눠서 계산

## 1.0.1 — 2026-11-19

- 애드온 목록에 아이콘 표시 (`icon.tga`)
- hyveo 애드온 센터에서 정보 바를 켜고 끄거나 잠글 수 있도록 공개 API(`LevelPace`) 추가

## 1.0.0 — 2026-11-19

- 첫 버전
- 정보 바: 레벨, 경험치 %, 시간당 경험치, 레벨업까지 남은 시간 (휴식 경험치 표시, 드래그 이동, 잠금)
- 상세 창 (`/lp`): 세션 통계, 최근 10분 속도, 퀘스트/사냥 경험치 구분, 남은 사냥 수, 레벨별 소요 시간 기록
- 한국어 / 영어 지원
- 포에버(한밤 기반)의 비밀 값(secret value)을 만나면 계산을 건너뛰도록 처리
