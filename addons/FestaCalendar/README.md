# 페스타 캘린더 (Festa Calendar)

와우 포에버 게임 달력의 축제에 맞춰 **다음 축제까지 D-day를 알려 주고, 축제 기간에는 화면을 살짝 꾸며 주는** 애드온입니다. 겨울 한정이 아니라 일 년 내내 쓰는 시즌 이벤트 애드온이에요.

Festa Calendar reads the in-game calendar of WoW Forever, shows a one-line countdown to the next festival, and adds light decorations while a festival is on. English notes are at the bottom.

- **만든 사람:** @hyveo
- **소스 / 버그 제보:** https://github.com/hyveo/wow-forever-addons ([이슈 남기기](https://github.com/hyveo/wow-forever-addons/issues))

## 받는 곳

페스타 캘린더는 **hyveo 애드온 센터에 함께 들어 있어요** (애드온 센터 1.2.0부터). 애드온 센터를 설치하면 `FestaCalendar` 폴더가 같이 설치돼요.

- **CurseForge:** <https://www.curseforge.com/wow/addons/hyveo-addon-center-hyveo>
- **zip:** [Releases](../../../../releases)에서 `HyveoCenter-버전.zip`을 받아 안에 든 폴더 두 개(`HyveoCenter`, `FestaCalendar`)를 `Interface\AddOns\`에 넣어요.
- **끄고 싶으면:** 애드온 센터(`/hv`)에서 페스타 캘린더를 골라 [끄기]를 누르거나, 설정(`/fs`)에서 꾸미기만 꺼도 돼요.

## 기능

**D-day 한 줄** — 미니맵 아래에 한 줄로 보여요

| 때 | 보이는 문구 |
|---|---|
| 축제 전 | `겨울맞이 축제 D-6` |
| 시작한 날 | `겨울맞이 축제 오늘 시작!` |
| 진행 중 | `겨울맞이 축제 진행 중 · 끝까지 17일` |
| 축제가 없을 때 | 다음 축제의 D-day |

- 마우스를 올리면 지금 진행 중인 축제와 다가오는 축제 3~4개가 날짜와 함께 보여요.
- 우클릭으로 잠금을 풀고 끌어서 옮길 수 있어요. 위치는 저장돼요.
- 축제 날짜는 게임 달력에서 읽어요. 못 읽으면 지난번에 읽어 둔 값이나 애드온 안의 날짜표를 써요.

**축제 시작 알림** — 축제가 시작된 날 처음 접속하면 채팅창에 한 줄 알려 줘요. 계정 전체에서 하루 한 번이에요.

**겨울맞이 축제 꾸미기** — 축제 기간에만 보여요

- 화면 맨 위의 반짝이는 조명 줄 (미니맵 쪽은 비워 둬요)
- D-day 한 줄 옆의 작은 크리스마스 트리
- 눈 내리기: 휴식 상태(도시·여관)에서만, 화면 위쪽에만 조금. 전투가 시작되면 바로 사라져요
- 크리스마스와 새해까지 카운트다운, 새해 0시의 짧은 불꽃
- 전부 클릭을 막지 않고, 설정에서 끌 수 있어요

다른 축제는 지금은 D-day와 알림만 지원하고, 꾸미기 테마는 업데이트로 추가할 예정이에요.

## 지원 언어

10개 언어를 지원해요: English, 한국어, Deutsch, Español (América Latina), Español (España), Français, Português, Русский, 简体中文, 繁體中文.

언어는 설정에서 고른 언어 → hyveo 애드온 센터에서 고른 언어 → 게임 언어 순으로 정해요. 축제 이름은 게임 달력에 나오는 이름 그대로 보여 줘요.

## 명령어

| 명령어 | 동작 |
|---|---|
| `/fs` | 설정 창 열기/닫기 |
| `/fs lock` (`잠금`) | 한 줄 위치 잠금/풀기 |
| `/fs reset` (`초기화`) | 한 줄 위치를 처음으로 |
| `/fs minimap` (`미니맵`) | 미니맵 버튼 보이기/숨기기 |
| `/fs errors` (`오류`) | 오류 기록 창 열기 |
| `/fs info` (`정보`) | 축제 날짜를 어디서 가져왔는지 채팅창에 보여 주기 |
| `/fs test` | 새해 불꽃 미리 보기 (겨울맞이 축제 기간에만) |

미니맵 버튼: 왼쪽 클릭 설정, 오른쪽 클릭 한 줄 잠금, 드래그로 버튼 이동.

## 설정

| 항목 | 기본값 |
|---|---|
| D-day 한 줄 보이기 | 켬 |
| 위치 잠금 | 켬 |
| 축제 시작 알림 | 켬 |
| 채팅 메시지 숨김 | 끔 |
| 겨울 소품 (조명, 트리) | 켬 |
| 눈 내리기 | 조금 (끄기 / 조금 / 보통) |
| 새해 불꽃 | 켬 |
| 미니맵 버튼 | 보이기 |
| 언어 | 자동 |

설정은 계정 단위로 저장돼요.

## 문제가 생기면

[GitHub 이슈](https://github.com/hyveo/wow-forever-addons/issues)에 아래 내용을 함께 남겨주세요.

- **오류가 나면**: 게임에서 `/fs errors`를 입력하면 오류 기록 창이 열려요. `Ctrl+A`, `Ctrl+C`로 복사해서 이슈에 붙여 넣어 주세요. 캐릭터·서버·계정 이름은 들어가지 않아요.
- **날짜가 안 맞으면**: 채팅창에 `/fs info`를 입력하면 나오는 내용과, 게임 달력에 보이는 축제 날짜를 알려 주세요.

## In English

- One line under the minimap counts down to the next festival, and switches to "days left" while one is running. Hover it for the list of current and upcoming festivals.
- Festival dates come from the in-game calendar. If it cannot be read, the addon uses the dates it saved last time, or its built-in table.
- During the Feast of Winter Veil you get a string of lights at the top of the screen, a small tree next to the line, light snow while resting, a Christmas and New Year countdown, and fireworks at New Year. Decorations never block clicks and can be turned off.
- Commands: `/fs` (settings), `/fs lock`, `/fs reset`, `/fs minimap`, `/fs errors`.
- 10 languages: English, 한국어, Deutsch, Español (América Latina), Español (España), Français, Português, Русский, 简体中文, 繁體中文.
- If something breaks: type `/fs errors`, press `Ctrl+A` then `Ctrl+C`, and paste it into a [GitHub issue](https://github.com/hyveo/wow-forever-addons/issues).

변경 내역은 [CHANGELOG.md](CHANGELOG.md)를 참고하세요.
