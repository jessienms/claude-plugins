# wezterm-imgview

Claude 가 작업 중에 여는 이미지(스크린샷·PNG 등)를 **WezTerm 위쪽 분할 창 하나**에 띄워, 이전/다음으로 넘겨 볼 수 있게 합니다.

Claude Code 는 이미지를 터미널에 그리지 않습니다. Claude 가 `Read` 로 이미지를 열어도 그 이미지는 모델에게만 보이고, 사용자 화면엔 경로만 남습니다. 이 플러그인은 그 경로를 받아 WezTerm 의 `imgcat` 으로 옆 창에 그려 줍니다.

## 동작

- Claude 가 `Read` 도구로 이미지(`png`·`jpg`·`jpeg`·`gif`·`bmp`·`webp`)를 열면 훅이 자동으로 뷰어에 보냅니다. 별도 지시가 필요 없습니다.
- 처음엔 Claude 창 **위쪽**에 뷰어 창을 하나 엽니다. 그 뒤로는 같은 창의 목록에 쌓이고 최신 이미지로 넘어갑니다. 창이 계속 늘어나지 않습니다. Claude 가 이미지 여러 장을 동시에 열어도 창은 하나만 엽니다(1.0.3 에서 수정).
- 이미지는 창 폭에 맞춰(비율 유지) 그립니다. 세로로 길면 마우스 휠로 스크롤해 봅니다.
- 원본이 창보다 크면 창의 픽셀 폭만큼 줄여서 보냅니다(보내는 데이터를 줄이려는 것).
- 같은 경로를 다시 열면(같은 이름으로 덮어쓴 스크린샷 등) 목록에 추가하지 않고 다시 그리기만 합니다.
- 뷰어는 Claude 세션 창마다 따로입니다. 세션 여러 개를 띄워도 각자 자기 뷰어를 씁니다.

### 뷰어 키

| 키 | 동작 |
|----|------|
| `←` / `p` | 이전 |
| `→` / `n` | 다음 |
| `Home` / `End` | 처음 / 최신 |
| `r` | 다시 그리기 |
| `q` / `Esc` | 닫기 (목록도 비움) |

### 직접 띄우기 — `/wezterm-imgview:show`

```
/wezterm-imgview:show C:\path\to\image.png
```

인자 없이 실행하면 대화에서 가장 최근에 다룬 이미지를 띄웁니다.

## WezTerm 밖에서는 아무것도 하지 않음

훅은 다음 조건을 모두 만족할 때만 동작하고, 아니면 출력 없이 바로 끝납니다.

- `WEZTERM_PANE` 환경 변수가 있음 — WezTerm 안에서 실행된 Claude Code
- `wezterm` CLI 와 `pwsh`(PowerShell 7) 가 PATH 에 있음
- `CLAUDE_IMGVIEW` 가 `0` 이 아님

그래서 다른 터미널, IDE, 데스크톱 앱에서는 영향이 없습니다. WezTerm 안에서 잠시 끄려면 `CLAUDE_IMGVIEW=0` 을 설정하세요. WezTerm 안에서 `claude -p` 같은 비대화형으로 돌려도 조건을 만족하면 뷰어가 뜨므로, 그런 스크립트에선 `CLAUDE_IMGVIEW=0` 을 함께 주세요.

## 요구 사항

- [WezTerm](https://wezterm.org/) (`wezterm` CLI 가 PATH 에)
- PowerShell 7 (`pwsh`)
- 훅 실행용 `bash` (Windows 에선 Claude Code 가 쓰는 Git Bash)

Windows 11 + WezTerm 에서 확인했습니다. macOS·Linux 는 `pwsh` 가 있으면 같은 방식으로 동작하도록 만들었지만 확인하지 않았습니다.

## 설치

마켓플레이스를 아직 추가하지 않았다면 [메인 README](../../README.md)를 참고하세요.

```
/plugin install wezterm-imgview@jessienms-plugins
```

## 상태 파일

`~/.claude/imgview/<WezTerm pane 번호>/` 에 목록(`list.txt`)과 뷰어 창 번호(`pane.txt`)를 둡니다. 뷰어를 `q` 로 닫으면 지워집니다.

## 알려진 점

- Windows 에선 WezTerm 이 ConPTY 를 거치기 때문에, 창이 막 생긴 직후 첫 그림이 어긋날 수 있습니다. 뷰어가 1초 안에 한 번 더 그려 바로잡고, 그래도 어긋나면 `r` 로 다시 그립니다.
- 뷰어는 커서를 숨기지 않습니다. ConPTY 는 커서가 숨겨져 있으면 커서 이동을 WezTerm 에 보내지 않아서, 이미지가 지정한 자리 대신 창 오른쪽 끝에 그려집니다. 그러면 창 폭을 넘친 부분이 옆 창 위에 드리워지고, 뷰어를 닫기 전까지 지워지지 않습니다(1.0.2 에서 수정).
