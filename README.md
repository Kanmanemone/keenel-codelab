# Keenel Codelab Agent Harness

배우고 싶은 개념이나 웹페이지 링크를 Agent 입력창에 적으면, 먼저 따라 할 단계 구성을 함께
확인하고 승인한 뒤 브라우저에서 볼 수 있는 Codelab HTML을 만드는 프로젝트입니다. 막연한
질문도 괜찮습니다. 초보자가 복사하고 실행하고 결과를 눈으로 확인할 수 있도록 구성합니다.

## 5분 안에 시작하기

### 1. Agent 입력창에 요청하기

아래 문장은 **터미널이 아니라 Codex 같은 Agent와 대화하는 입력창**에 적습니다.

```text
Git의 브랜치가 뭔지 직접 따라 하면서 배우고 싶어.
```

웹 문서를 바탕으로 배우려면 이렇게 적어도 됩니다.

```text
이 페이지를 초보자용 Codelab으로 만들어줘: https://example.com/guide
```

Agent는 대상 학습자, 학습 결과, 예상 시간과 모든 단계의 이름·목적·완료 신호를 먼저
제안합니다. 접근하지 못한 URL의 내용은 추측하지 않고, 붙여 넣기나 공개 링크 같은 복구
방법을 안내합니다.

### 2. 단계 구성을 확인하고 승인하기

단계를 바꾸려면 `두 번째 단계를 삭제하고 마지막 단계 이름을 완료 확인으로 바꿔줘`처럼
말합니다. Agent가 전체 제안을 새 버전으로 다시 보여 줍니다.

제작을 시작하려면 명확하게 답합니다.

```text
최신 단계 구성으로 만들어줘.
```

`좋아요`나 질문만으로는 제작을 시작하지 않습니다. 최신 제안을 명시적으로 승인해야 내부
Markdown 작성과 HTML 변환이 시작됩니다.

### 3. 결과 열기

완료 응답은 주 진입 파일을 다음 형태로 알려 줍니다.

```text
dist/codelabs/{request-id}/{codelab-id}/index.html
```

`index.html`을 브라우저로 열어 단계 제목과 마지막 완료 신호를 확인합니다. `img`와
`codelab.json` 같은 형제 파일도 필요하므로 `index.html`만 떼어 내지 말고 패키지 폴더
전체를 함께 보존하세요.

## 준비 사항

- Windows 10/11 x64
- Windows PowerShell 5.1 이상 또는 PowerShell 7
- 첫 실행 때 GitHub Releases에 연결할 네트워크

CLaaT, Go, Node.js, Python을 따로 설치하거나 PATH를 바꿀 필요가 없습니다. 고정된 CLaaT
버전이 캐시에 없으면 프로젝트가 공식 GitHub URL에서 자동으로 내려받고 크기와 SHA-256을
검증한 뒤에만 실행합니다. 이후에는 검증된 캐시를 재사용합니다.

## 개발자가 확인하기

저장소 루트의 PowerShell에서 실행합니다.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\Ensure-Claat.ps1 -PassThru
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\Export-Codelab.ps1 `
  -Source .\tests\fixtures\minimal-codelab.md -RequestId quickstart -PassThru
```

성공하면 첫 명령은 검증된 `claat.exe` 절대 경로만, 둘째 명령은 생성된 `index.html` 절대
경로만 출력합니다. 전체 재현 절차와 기대값은
[`specs/001-generate-codelab/quickstart.md`](specs/001-generate-codelab/quickstart.md)에 있습니다.

테스트는 현재 프로세스에만 실행 정책 예외를 적용합니다.

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
Invoke-Pester .\tests\unit
Invoke-Pester .\tests\integration
```

## 프로젝트 구조와 진행 상태

- `.agents/skills/generate-codelab/`: Agent 진입점과 개념·URL·수정·작성 흐름
- `config/`, `templates/`: CLaaT 잠금과 Markdown 뼈대
- `scripts/`: 도구 자동 준비와 안전한 HTML 변환
- `tests/`: 단위·통합 테스트, fixture, 사용자 관점 평가
- `.tools/`, `.work/`, `dist/`: 추적하지 않는 도구 캐시·내부 원본·생성 결과

구현 단계와 현재 상태는 [`tasks.md`](specs/001-generate-codelab/tasks.md)가 기준입니다.

현재 구현은 완료 상태입니다. Windows PowerShell 5.1과 portable PowerShell 7.6.2에서 실제
준비·변환을 확인했고, 단위·통합·성능·Agent 계약 평가를 통과했습니다. 검증 명령은 위의
두 `Invoke-Pester` 명령이며, 전체 수동 경로는 Quick Start 문서가 기준입니다.

## 용어

- 단계 제안: 본문을 만들기 전에 확인하는 전체 학습 순서
- 명시적 승인: 최신 제안으로 제작을 시작하라고 분명히 허용하는 답
- CLaaT: Markdown을 Codelab HTML 패키지로 변환하는 도구
- 완료 신호: 명령 결과나 화면 변화처럼 학습자가 성공을 직접 확인하는 기준

## 막혔을 때

| 증상 | 원인 | 가장 짧은 복구 |
|---|---|---|
| 스크립트 실행이 차단됨 | Windows 실행 정책 | 예시처럼 해당 명령에만 `-ExecutionPolicy Bypass` 사용 |
| CLaaT 다운로드 실패 | 네트워크 또는 GitHub 접근 제한 | 연결을 확인하고 같은 명령 재실행 |
| 무결성 오류 | 불완전하거나 변조된 다운로드 | 안내된 프로젝트 캐시 파일만 지우고 재실행 |
| source invalid | metadata, 단계 또는 placeholder 규칙 위반 | 진단이 가리킨 Markdown 한 곳을 고친 뒤 재실행 |
| URL을 읽을 수 없음 | 로그인·권한·네트워크 | 본문을 붙여 넣거나 공개 대체 URL 제공 |
| 기존 HTML이 걱정됨 | 새 변환 실패 | wrapper는 검증 전 기존 성공 패키지를 교체하지 않으므로 원인을 고쳐 재시도 |
