# Changelog · 변경 내역

Each version lists English first, then Korean. 버전마다 영어를 먼저, 한국어를 그다음에 적습니다.

## 1.2.0 — 2026-12-28

**English**

- **Festa Calendar now comes with Addon Center.** It reads the in-game calendar, shows a one-line countdown to the next festival, and adds light decorations during the Feast of Winter Veil (lights, a small tree, snow while resting, New Year fireworks). Installing Addon Center also installs the `FestaCalendar` folder
- Festa Calendar is in the addon list: open its settings (`/fs`), switch its D-day line and winter decorations on or off, or turn the whole addon off
- Type `/hv fs` to open Festa Calendar
- The shared error log now also covers Festa Calendar
- Pick Festa Calendar in the list to see the next festival and its D-day right in the Addon Center window

**한국어**

- **페스타 캘린더가 애드온 센터에 함께 들어 있어요.** 게임 달력을 읽어 다음 축제까지 D-day를 한 줄로 보여 주고, 겨울맞이 축제 기간에는 화면을 살짝 꾸며요 (조명, 작은 트리, 휴식 중 눈, 새해 불꽃). 애드온 센터를 설치하면 `FestaCalendar` 폴더도 같이 설치돼요
- 애드온 목록에 페스타 캘린더가 생겼어요: 설정 열기(`/fs`), D-day 한 줄과 겨울 소품 켜고 끄기, 애드온 통째로 끄기
- `/hv fs`로 페스타 캘린더를 열 수 있어요
- 오류 기록이 페스타 캘린더의 오류도 함께 모아요
- 목록에서 페스타 캘린더를 고르면 다음 축제와 D-day를 애드온 센터 창에서 바로 볼 수 있어요

## 1.1.0 — 2026-11-25

**English**

- Error log: if one of hyveo's addons hits an error, it is quietly written down instead of being lost. Open it with `/hv errors`, copy it, and post it in a GitHub issue or a CurseForge comment. It holds no character, realm or account names
- The addon center window has an "Error log" button
- The log covers CenterBar, LevelPace and hyveo Addon Center together, whichever of them you open it from

**한국어**

- 오류 기록: hyveo 애드온에서 오류가 나면 사라지지 않고 조용히 적어 둬요. `/hv 오류`(또는 `/hv errors`)로 열어서 복사한 뒤 GitHub 이슈나 CurseForge 댓글에 올려 주세요. 캐릭터·서버·계정 이름은 들어가지 않아요
- 애드온 센터 창에 "오류 기록" 버튼이 생겼어요
- 센터바, 레벨페이스, hyveo 애드온 센터의 오류를 한곳에 모아 보여 줘요. 어느 애드온에서 열어도 같은 기록이에요

## 1.0.0 — 2026-11-21

**English**

- First stable release
- Now in 10 languages: English, 한국어, Deutsch, Español (América Latina), Español (España), Français, Português, Русский, 简体中文, 繁體中文
- New language picker on the left side of the center. It sets the language for all hyveo addons (CenterBar and LevelPace follow it). Default is "Auto" (game language); changes apply after reloading the UI
- Minimap button: click to open the center, drag to move it around the minimap, `/hv minimap` to hide it
- Minimap button tooltip, addon list title and description are translated too

**한국어**

- 첫 정식 버전
- 10개 언어 지원: English, 한국어, Deutsch, Español (América Latina), Español (España), Français, Português, Русский, 简体中文, 繁體中文
- 센터 왼쪽에 언어 선택 추가. 여기서 고른 언어를 모든 hyveo 애드온(센터바, 레벨페이스)이 따라가요. 기본값은 "자동"(게임 언어)이고, UI를 다시 불러오면 적용돼요
- 미니맵 버튼: 클릭하면 센터가 열리고, 드래그로 미니맵 둘레를 따라 옮기고, `/hv minimap`으로 숨겨요
- 미니맵 버튼 툴팁, 애드온 목록의 이름·설명도 언어별로 나와요

## 0.1.1 — 2026-11-19

- 센터바 원래 명령어 표시를 `/cb`로 변경
- 아이콘을 hyveo 로고(F안)로 변경

## 0.1.0 — 2026-11-19

- 첫 버전
- 레벨페이스·센터바 상태/버전 표시, 켜기/끄기, 창 열기
- 빠른 설정 (레벨페이스 정보 바 보이기·잠금, 센터바 전투 중에만·마우스 올렸을 때만 보이기)
- `/hv lp`, `/hv cb`, `/hv help` 명령어로 각 애드온 바로 열기
- 여는 곳: `/hv`(또는 `/hyveo`) 명령어, 미니맵 옆 애드온 메뉴, 게임 설정 > 애드온
- 설치 안 된 애드온 받는 곳 / 버그 제보 주소 복사
