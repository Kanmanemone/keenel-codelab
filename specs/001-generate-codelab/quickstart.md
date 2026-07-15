# Quick Start Validation: Codelab 생성 Agent Harness

이 문서는 구현 완료 후, 처음 참여한 개발자가 CLaaT를 따로 설치하지 않고 Markdown에서
HTML Codelab까지 전체 흐름을 검증하는 절차다. 각 단계는 실행 위치, 행동, 성공 신호와
복구 방법을 함께 제공한다.

## Progress

| Step | Outcome | Status Before Run |
|------|---------|-------------------|
| 1 | 환경과 추적 파일 확인 | 완료 |
| 2 | 지정 버전 CLaaT 자동 준비 | 완료 |
| 3 | 검증된 캐시 재사용 | 완료 |
| 4 | Markdown fixture를 HTML로 변환 | 완료 |
| 5 | 최종 HTML과 단계 구조 확인 | 완료 |
| 6 | 자동 복구와 테스트 확인 | 완료 |

**Current step**: 완료

**Next action**: 필요할 때 같은 명령으로 회귀 검증한다.

**Blocker**: 없음

## Prerequisites

- Windows 10 또는 11 x64
- Windows PowerShell 5.1 이상
- 이 저장소의 checkout
- 첫 실행에만 GitHub Releases로 HTTPS 연결

CLaaT, Go, Python, Node.js를 따로 설치하거나 PATH를 수정할 필요가 없다.

## 1. 환경과 추적 파일 확인

**실행 위치**: 저장소 루트

```powershell
$PSVersionTable.PSVersion
Get-Item .\config\claat.lock.json
Get-Item .\scripts\Ensure-Claat.ps1
Get-Item .\scripts\Export-Codelab.ps1
Get-Item .\tests\fixtures\minimal-codelab.md
```

**성공 신호**: PowerShell 버전과 다섯 파일의 경로가 오류 없이 표시된다.

**문제가 생기면**:

- `경로를 찾을 수 없습니다`: 구현 작업이 완료됐는지와 현재 위치가 저장소 루트인지
  확인한다.
- 스크립트 실행이 차단됨: 아래 명령처럼 현재 프로세스에만 `ExecutionPolicy Bypass`를
  사용한다. 시스템 정책을 영구 변경하지 않는다.

## 2. 지정 버전 CLaaT 자동 준비

실제 프로젝트 캐시를 건드리지 않도록 Quick Start 전용 캐시를 사용한다.

**실행 위치**: 저장소 루트

```powershell
$QuickstartCache = Join-Path $PWD '.tmp\quickstart-claat'
$Claat = powershell -NoProfile -ExecutionPolicy Bypass -File `
  .\scripts\Ensure-Claat.ps1 `
  -CacheRoot $QuickstartCache `
  -PassThru

$Claat
Get-FileHash -Algorithm SHA256 -LiteralPath $Claat
& $Claat version
```

**성공 신호**:

- 실행 파일 경로가 `.tmp\quickstart-claat\v2.2.6\windows-amd64\claat.exe` 아래에 있다.
- SHA-256이
  `e6883d05e93c4816e1ed64b797aaaa94af652a51a3826ed477fb14be0ce79379`이다.
- 버전 출력은 `2.2.5-2023-06-15T18:32:06Z-872cbcf`이다. 릴리스 태그와 내부 버전 문자열의
  차이는 알려진 upstream 특성이며 해시가 잠금 기준이다.

**문제가 생기면**:

- 다운로드 오류: `https://github.com/googlecodelabs/tools/releases/tag/v2.2.6`에 접속 가능한지
  확인하고 같은 명령을 다시 실행한다.
- 무결성 오류: 실행 파일이 사용되지 않았는지 확인한 뒤 Quick Start 캐시만 삭제하고
  재시도한다.

## 3. 검증된 캐시 재사용

2단계와 같은 명령을 다시 실행한다.

```powershell
$SecondPath = powershell -NoProfile -ExecutionPolicy Bypass -File `
  .\scripts\Ensure-Claat.ps1 `
  -CacheRoot $QuickstartCache `
  -PassThru

$SecondPath -eq $Claat
```

**성공 신호**: `True`가 표시되고 추가 다운로드 없이 즉시 끝난다. 검증된 캐시가 있으면
네트워크 연결이 없어도 성공해야 한다.

## 4. Markdown을 HTML Codelab으로 변환

**실행 위치**: 저장소 루트

```powershell
$EntryHtml = powershell -NoProfile -ExecutionPolicy Bypass -File `
  .\scripts\Export-Codelab.ps1 `
  -Source .\tests\fixtures\minimal-codelab.md `
  -RequestId quickstart `
  -OutputRoot .\dist\codelabs `
  -CacheRoot $QuickstartCache `
  -PassThru

$EntryHtml
Get-Item -LiteralPath $EntryHtml
Get-Item -LiteralPath (Join-Path (Split-Path $EntryHtml) 'codelab.json')
```

**성공 신호**:

- `-PassThru`를 사용했으므로 진입 파일의 절대 경로 한 줄이 표시된다.
- 진입 파일이 `dist\codelabs\quickstart\minimal-codelab\index.html`에 존재한다.
- 같은 디렉터리에 `codelab.json`과 CLaaT가 만든 형제 자산이 존재한다.

**문제가 생기면**:

- source invalid: 출력에 표시된 metadata 또는 단계 규칙을 fixture에서 수정한다.
- export failed: 정제된 CLaaT 진단과 재시도 명령을 확인한다.
- output validation failed: staging 경로를 확인하되 기존 성공 패키지는 삭제하지 않는다.

## 5. HTML 내용 확인

```powershell
$Html = Get-Content -Raw -Encoding UTF8 -LiteralPath $EntryHtml
$Html -match '최소 Codelab'
$Html -match '환경 확인'
$Html -match '완료 확인'
```

**성공 신호**: 세 검사가 모두 `True`다. 필요하면 다음 명령으로 브라우저에서 연다.

```powershell
Start-Process -FilePath $EntryHtml
```

로컬 `file://`로 열 때 일부 아이콘이 보이지 않을 수 있다. 단계 제목과 본문이 표시되면
변환 자체는 성공이다. 배포 검증에서는 전체 패키지를 정적 웹 서버로 제공한다.

## 6. 누락된 실행 파일 자동 복구 확인

Quick Start 전용 캐시의 실행 파일만 삭제하고 같은 준비 명령을 다시 실행한다.

```powershell
$QuickstartRoot = [System.IO.Path]::GetFullPath($QuickstartCache)
$Executable = [System.IO.Path]::GetFullPath($Claat)
if (-not $Executable.StartsWith($QuickstartRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
  throw 'Quick Start 캐시 밖의 파일은 삭제할 수 없습니다.'
}

Remove-Item -LiteralPath $Executable -Force
$Recovered = powershell -NoProfile -ExecutionPolicy Bypass -File `
  .\scripts\Ensure-Claat.ps1 `
  -CacheRoot $QuickstartCache `
  -PassThru

(Get-FileHash -Algorithm SHA256 -LiteralPath $Recovered).Hash.ToLowerInvariant()
```

**성공 신호**: 누락된 파일이 자동 다운로드되고 잠금 SHA-256이 다시 표시된다.

## Maintainer Test Suite

Pester 3.4 이상이 준비된 개발 환경에서는 다음을 실행한다. Pester는 최종 사용자의 Codelab 생성에
필요한 의존성이 아니다.

```powershell
Invoke-Pester .\tests\unit
Invoke-Pester .\tests\integration
```

**성공 신호**: 캐시 적중, 누락 다운로드, 잘못된 해시 거부, 부분 파일 정리, 실제 HTML
변환, 기존 성공 출력 보존 시나리오가 모두 통과한다.

## Cleanup

검증 결과를 더 이상 보존하지 않을 때 Quick Start 전용 경로만 정리한다.

```powershell
$Targets = @(
  [System.IO.Path]::GetFullPath((Join-Path $PWD '.tmp\quickstart-claat')),
  [System.IO.Path]::GetFullPath((Join-Path $PWD 'dist\codelabs\quickstart'))
)
$Root = [System.IO.Path]::GetFullPath($PWD)

foreach ($Target in $Targets) {
  if (-not $Target.StartsWith($Root, [System.StringComparison]::OrdinalIgnoreCase)) {
    throw "저장소 밖의 경로는 정리할 수 없습니다: $Target"
  }
  if (Test-Path -LiteralPath $Target) {
    Remove-Item -LiteralPath $Target -Recurse -Force
  }
}
```

**최종 완료 신호**: 별도 CLaaT 설치 없이 자동 준비, 캐시 재사용, Markdown → HTML 변환,
HTML 구조 확인과 누락 파일 복구를 모두 재현했다.

## Verified run

2026-07-15에 Windows PowerShell 5.1과 PATH를 바꾸지 않은 portable PowerShell 7.6.2에서
준비와 변환을 검증했다. 깨끗한 성능 캐시의 첫 다운로드는 23.946초, 약 1 MB 원본 변환은
0.450초, 30단계 변환은 0.165초였다. 공식 CLaaT SHA-256, 내부 버전, HTML 제목과 두 단계,
`codelab.json`, 누락 실행 파일의 자동 복구가 모두 기대값과 일치했다.
