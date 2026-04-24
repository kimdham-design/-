# MindMap Glass

간결한 macOS 마인드맵 앱입니다.

## 현재 동작

- 카드를 한 번 클릭하면 선택
- 카드를 더블클릭하면 접기 / 펼치기
- 오른쪽 편집 패널에서 제목과 메모를 바로 수정
- 입력 내용은 자동 저장
- 편집 패널은 상단 `편집` 버튼으로 숨김 가능

## 저장 형식

- 파일 저장: JSON
- 앱 시작 시 `새로 만들기` 또는 `열기` 선택 가능
- 작업 중 `저장`, `다른 이름으로 저장` 지원

## 로컬 실행

아래 스크립트를 한 번 실행하면 `.app` 번들이 생성됩니다.

```bash
./build-app.sh
```

생성 위치:

`dist/MindMap Glass.app`

이제 Finder에서 `MindMap Glass.app`를 더블클릭하면 터미널 창 없이 실행됩니다.

## 개발용 실행

```bash
swift run MindMapGlass
```

## GitHub 배포

이 저장소는 공개 업로드를 고려해 아래 항목을 기본 제외합니다.

- `.build`
- `build`
- `dist`
- `.DS_Store`
- 로컬 앱 심링크

GitHub에서 배포 파일을 만들려면:

1. 저장소를 GitHub에 푸시합니다.
2. `Actions` 탭에서 `Build macOS App` 워크플로를 실행하거나 `v1.0.0` 같은 태그를 푸시합니다.
3. 완료되면 아티팩트에서 `.app` 과 `.zip` 파일을 다운로드합니다.

수동으로 ZIP까지 만들려면:

```bash
./archive-app.sh
```
