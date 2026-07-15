# Contract: CLaaT Tool Bootstrap and HTML Export

## Locked Tool

`config/claat.lock.json`은 다음 의미를 가진다.

```json
{
  "name": "claat",
  "releaseTag": "v2.2.6",
  "platform": "windows-amd64",
  "assetName": "claat-windows-amd64.exe",
  "downloadUrl": "https://github.com/googlecodelabs/tools/releases/download/v2.2.6/claat-windows-amd64.exe",
  "sizeBytes": 9737216,
  "sha256": "e6883d05e93c4816e1ed64b797aaaa94af652a51a3826ed477fb14be0ce79379",
  "reportedVersion": "2.2.5-2023-06-15T18:32:06Z-872cbcf"
}
```

구현은 URL의 호스트가 `github.com`이고 경로가 잠금 값과 정확히 일치하는지 확인한다.
버전이나 URL을 런타임 인자로 임의 변경할 수 없다.

## Ensure-Claat.ps1

### Invocation

```powershell
.\scripts\Ensure-Claat.ps1 [-CacheRoot <path>] [-PassThru]
```

### Defaults

- Lock file: `config/claat.lock.json`
- Cache root: `.tools/claat`
- Executable:
  `.tools/claat/v2.2.6/windows-amd64/claat.exe`

### Success

- 종료 코드 `0`
- 크기와 SHA-256이 잠금 값과 일치하는 실행 파일 존재
- `-PassThru` 사용 시 검증된 실행 파일의 절대 경로만 출력
- 캐시 적중이면 네트워크 요청 없음

### Failure

| Exit Code | Meaning | Required Diagnostic |
|-----------|---------|---------------------|
| 10 | lock invalid | 잘못된 필드와 수정할 파일 경로 |
| 11 | unsupported platform | 감지한 OS/architecture와 지원 값 |
| 12 | download failed | 공식 URL, 네트워크 원인, 재시도 명령 |
| 13 | integrity mismatch | 기대·실제 크기/해시; 실행 금지 사실 |
| 14 | cache write failed | 대상 경로와 권한/잠금 원인 |

부분 파일은 `{assetName}.{process-id}.{random}.part` 형태로 만들고 성공 여부와 관계없이
정리한다. 검증되지 않은 파일은 실행하지 않는다.

## Export-Codelab.ps1

### Invocation

```powershell
.\scripts\Export-Codelab.ps1 -Source <codelab.md> -RequestId <id> [-OutputRoot <path>] [-CacheRoot <path>] [-PassThru]
```

### Preconditions

- Source가 존재하고 `.md` 확장자이며 1 MB 이하
- Source 경로와 output 경로가 정규화 후 허용된 root 안에 있음
- metadata id가 유효함
- Markdown 계약 검증 통과
- `Ensure-Claat.ps1`이 검증된 실행 파일을 반환

### Process

1. `.work/codelabs/{request-id}/export-{job-id}` staging 생성
2. 검증된 실행 파일로 다음 인자 배열 실행:
   `export`, `-f`, `html`, `-o`, `{staging}`, `{source}`
3. CLaaT exit code와 stdout/stderr 캡처
4. `{staging}/{codelab-id}/index.html`과 `codelab.json` 검증
5. 제목, 승인된 단계 이름, 미해결 placeholder, 로컬 자산 참조 검사
6. 기존 destination을 보존한 채 검증된 디렉터리만 최종 위치로 교체

PowerShell 명령 문자열을 이어 붙이지 않고 인자 배열로 프로세스를 호출해 경로와 입력이
셸 코드로 해석되지 않게 한다.

### Success

- 종료 코드 `0`
- `-PassThru` 사용 시 최종 `index.html` 절대 경로 출력
- stdout에 상태 `완료`, codelab id, source hash, tool hash 포함

### Failure

| Exit Code | Meaning | Required Recovery |
|-----------|---------|-------------------|
| 20 | source invalid | 위반한 Markdown 규칙과 파일 위치 표시 |
| 21 | tool unavailable | Ensure-Claat 진단과 재시도 명령 전달 |
| 22 | claat export failed | CLaaT exit code와 정제된 stderr 표시 |
| 23 | output validation failed | 누락 또는 불일치한 파일·단계 표시 |
| 24 | publish move failed | staging 보존 여부와 권한 복구 안내 |

실패 시 기존 최종 패키지를 삭제하거나 덮어쓰지 않는다.

## Generated HTML Contract

- 패키지 경로: `dist/codelabs/{request-id}/{codelab-id}/`
- 기본 진입 파일: `index.html`
- 필수 메타데이터 파일: `codelab.json`
- 내부 Markdown은 `.work`에 유지하며 HTML을 직접 편집하지 않는다.
- 사용자에게 `index.html`을 주 파일로 제시하되 패키지의 형제 자산을 함께 보존하라고
  안내한다.
