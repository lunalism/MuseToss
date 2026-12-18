<div align="center">

# Muse&Toss

### Muse와 토스증권 WTS를 한 화면에서

왼쪽에는 Muse, 오른쪽에는 토스증권.<br>
창을 오가지 않고 대화와 차트를 나란히 볼 수 있는 비공식 macOS 분할 화면 앱입니다.

`macOS 13+` · `Apple Silicon / Intel` · `Swift + AppKit + WebKit` · `MIT License`

![Muse&Toss 첫 화면 미리보기](docs/preview.svg)

<sub>개인정보와 실제 계좌 정보를 포함하지 않은 미리보기 이미지입니다.</sub>

</div>

---

## 왜 만들었나요?

Muse와 투자 화면을 함께 보고 싶을 때 브라우저 창을 계속 전환하는 게 번거로웠습니다.

Muse&Toss는 두 웹사이트를 하나의 맥 앱 창에 나란히 띄웁니다. 가운데 경계선을 움직여 원하는 비율로 조절하고, 필요하면 좌우 위치도 바꿀 수 있습니다.

| Muse | 토스증권 WTS |
| :---: | :---: |
| 대화, 분석, 메모 | 차트, 종목, 주문 화면 |
| 왼쪽 또는 오른쪽 배치 | 왼쪽 또는 오른쪽 배치 |

## 주요 기능

- **분할 화면** — Muse와 토스증권 WTS를 한 창에서 동시에 표시
- **자유로운 비율 조절** — 가운데 경계선을 드래그해 너비 변경
- **빠른 비율 프리셋** — 30:70, 40:60, 50:50
- **좌우 전환** — Muse와 토스증권의 위치를 한 번에 교환
- **개별 탐색 버튼** — 각 화면마다 뒤로, 앞으로, 새로고침, 처음 화면 제공
- **로그인 팝업 지원** — 인증 창을 별도 창으로 열고 쿠키와 세션 공유
- **다운로드 지원** — 웹에서 받은 파일을 macOS 다운로드 폴더에 저장
- **유니버설 앱** — Apple Silicon과 Intel Mac 모두 지원

## 설치 및 실행

현재는 빌드된 앱을 배포하지 않고 소스 코드만 제공합니다. 각자 자기 Mac에서 빌드해 사용하는 방식입니다.

### 요구 사항

- macOS 13 이상
- Apple Command Line Tools

Swift 컴파일러가 없다면 먼저 설치합니다.

```zsh
xcode-select --install
```

### 빌드

저장소를 내려받은 뒤 프로젝트 폴더에서 실행합니다.

```zsh
git clone https://github.com/lunalism/MuseToss.git
cd MuseToss
chmod +x build.sh
./build.sh
open 'Muse&Toss.app'
```

빌드가 끝나면 프로젝트 폴더에 `Muse&Toss.app`이 생성됩니다. 자주 사용한다면 응용 프로그램 폴더로 옮겨도 됩니다.

## 사용 방법

1. 앱을 실행합니다.
2. 왼쪽 Muse 화면에서 로그인합니다.
3. 오른쪽 토스증권 화면에서 QR 또는 휴대폰 인증으로 로그인합니다.
4. 가운데 경계선이나 상단 프리셋으로 화면 비율을 조절합니다.

로그인 쿠키는 macOS 웹뷰의 기본 저장소에 보관되므로 다음 실행 때도 로그인 상태가 유지될 수 있습니다. 다만 각 서비스의 보안 정책에 따라 다시 인증을 요구할 수 있습니다.

## 개인정보와 보안

Muse&Toss는 두 웹사이트를 나란히 보여주는 웹뷰 앱입니다.

- 토스증권 계좌 정보나 보유 종목을 읽지 않습니다.
- API 키를 요구하거나 저장하지 않습니다.
- 주문을 대신 실행하지 않습니다.
- 비밀번호와 인증번호는 각 웹사이트에서 직접 입력합니다.
- 앱 코드나 파일에 비밀번호, 인증번호, API 키를 넣지 마세요.

## 주의 사항

- 이 앱은 Muse나 토스증권의 공식 앱이 아닙니다.
- Muse, 토스증권 및 관련 상표와 서비스 명칭의 권리는 각 권리자에게 있습니다.
- 웹사이트 정책이 바뀌면 로그인이나 일부 기능이 웹뷰에서 제한될 수 있습니다.
- 빌드된 앱을 인터넷으로 배포하면 Apple 공증이 없어 Gatekeeper 경고가 표시될 수 있습니다.
- 투자 판단과 주문은 전적으로 사용자 본인의 책임입니다.

## English summary

**Muse&Toss** is an unofficial macOS split-screen app for viewing Muse and Toss Securities WTS side by side in one window. It supports adjustable pane ratios, side swapping, individual navigation controls, and login popups with shared cookies.

The app does not read brokerage account data, store API keys, or place orders. Users sign in directly on each website and build the app locally from source.

## License

MIT License. 자세한 내용은 [LICENSE](LICENSE)를 확인하세요.
