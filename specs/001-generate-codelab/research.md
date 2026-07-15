# Phase 0 Research: Codelab 생성 Agent Harness

**Date**: 2026-07-15

## 1. CLaaT 버전과 Windows 실행 파일

**Decision**: 공식 Google Codelabs Tools 릴리스 `v2.2.6`의 Windows x64 자산
`claat-windows-amd64.exe`를 고정한다.

- URL: `https://github.com/googlecodelabs/tools/releases/download/v2.2.6/claat-windows-amd64.exe`
- 파일 크기: `9,737,216` bytes
- SHA-256: `e6883d05e93c4816e1ed64b797aaaa94af652a51a3826ed477fb14be0ce79379`
- 공식 릴리스: [googlecodelabs/tools v2.2.6](https://github.com/googlecodelabs/tools/releases/tag/v2.2.6)
- 확인한 실행 결과: `claat version`은
  `2.2.5-2023-06-15T18:32:06Z-872cbcf`를 보고함

**Rationale**: `v2.2.6`은 공식 저장소의 마지막 릴리스이며 Windows x64 실행 파일을
제공한다. 공식 릴리스 자산을 2026-07-15에 두 번 내려받아 같은 크기와 SHA-256을
확인했다. 릴리스 태그와 바이너리 내부 버전이 다르므로 내부 문자열이 아니라 URL, 크기,
SHA-256의 조합을 잠금 기준으로 사용한다.

**Alternatives considered**:

- `latest` URL: 향후 내용이 달라질 수 있고 재현 가능한 검증이 불가능해 제외.
- `go install ...@latest`: 사용자에게 Go 설치를 요구하고 버전이 고정되지 않아 제외.
- 실행 파일을 Git에 커밋: 저장소가 무거워지고 배포 책임이 커져 제외.
- x86 실행 파일: 현재 대상인 Windows x64보다 제약이 많아 제외.

## 2. 보관된 upstream에 대한 정책

**Decision**: CLaaT 버전을 자동 승격하지 않고 잠금 파일 변경을 명시적인 유지보수 작업으로
처리한다.

**Rationale**: [공식 저장소](https://github.com/googlecodelabs/tools)는 2025-12-16에
보관되어 읽기 전용이 됐다. 새 버전 탐색이나 자동 업데이트는 실익이 없고 공급망 변화를
숨길 수 있다. 잠금 변경 시 공식 자산, 크기, 해시, 변환 fixture를 다시 검증한다.

**Alternatives considered**:

- 실행할 때마다 최신 릴리스 확인: 보관 저장소이고 결정성을 해쳐 제외.
- 비공식 fork 사용: 사용자가 요구한 CLaaT와 공급 주체가 달라져 제외.

## 3. Markdown에서 HTML로 변환

**Decision**: 내부 원본은 CLaaT Markdown 형식으로 만들고
`claat export -f html -o {staging-directory} {source.md}`를 실행한다.

**Rationale**: 공식 문서는 Markdown 입력과 HTML 출력을 지원하며 HTML이 기본 형식이라고
명시한다. `export`는 Codelab ID를 이름으로 하는 디렉터리와 `index.html`을 포함한 정적
산출물을 만든다. 승인된 Markdown을 단일 원본으로 유지하면 HTML과 별도로 내용을
수정하는 이중 원본 문제를 피할 수 있다.

**Alternatives considered**:

- `offline` 형식: 단순 HTML에는 유용하지만 사용자가 요청한 표준 Codelab HTML 경험과
  달라 기본값에서 제외.
- 다른 Markdown 렌더러: Codelab 메타데이터와 단계 UI를 보존하지 못해 제외.
- 내장 템플릿 복제·수정: 고정 바이너리만으로 충분한 MVP에 불필요한 유지보수라 제외.

## 4. 도구 자동 준비와 무결성

**Decision**: `config/claat.lock.json`을 신뢰 기준으로 삼고
`.tools/claat/v2.2.6/windows-amd64/claat.exe`를 프로젝트 로컬 캐시로 사용한다.

1. 캐시 파일이 있고 크기와 SHA-256이 일치하면 즉시 재사용한다.
2. 없거나 불일치하면 동일 디렉터리의 고유한 `.part` 경로에 HTTPS 다운로드한다.
3. 다운로드된 파일의 크기와 SHA-256을 검증한다.
4. 검증에 성공한 파일만 원자적으로 `claat.exe`로 이동한다.
5. 실패하면 부분 파일을 삭제하고 기존의 검증된 실행 파일은 훼손하지 않는다.

**Rationale**: 사용자는 별도 설치나 PATH 설정 없이 기능을 사용할 수 있고, 첫 준비 후에는
네트워크 없이도 변환할 수 있다. 원자적 교체와 해시 검증은 손상 파일 실행을 막는다.

**Alternatives considered**:

- 시스템 PATH에서 `claat` 탐색: 사용자 환경에 따라 결과가 달라지고 버전을 보장하지 못해
  제외.
- 매번 다운로드: 느리고 오프라인 사용을 막아 제외.
- 파일 존재만 검사: 손상·변조된 실행 파일을 신뢰하게 되어 제외.

## 5. 승인 게이트와 대화 상태

**Decision**: 각 StepProposal에 증가하는 버전과 결정적 fingerprint를 부여하고,
ApprovalDecision은 그 버전과 fingerprint를 함께 참조한다. 단계 수, 이름, 순서, 목적,
대상 수준이 바뀌면 새 제안이 되어 이전 승인은 무효다.

**Rationale**: 사용자의 일반적인 긍정 표현이나 오래된 제안에 대한 승인을 현재 구조의
승인으로 오해하지 않게 한다. 본문 작성 및 변환은 승인된 제안과 일치할 때만 시작한다.

**Alternatives considered**:

- 최근 메시지의 긍정 표현을 자동 승인: 모호하고 FR-006~009를 위반해 제외.
- 승인 후 자유로운 단계 변경: 사용자 중간 점검의 의미를 없애므로 제외.

## 6. HTML 산출물 반환 단위

**Decision**: `dist/codelabs/{request-id}/{codelab-id}/index.html`을 사용자에게 기본 진입
파일로 제시하고 같은 디렉터리의 CLaaT 생성 자산을 함께 보존한다.

**Rationale**: CLaaT HTML은 단일 문자열이 아니라 정적 Codelab 패키지다. `index.html`을
주 파일로 명확히 표시하면서 형제 자산을 보존해야 렌더링이 깨지지 않는다. 공식 저장소도
생성 결과가 정적 HTML이며 정적 호스팅으로 배포할 수 있다고 설명한다.

**Alternatives considered**:

- `index.html`만 떼어 반환: 형제 자산이나 메타데이터 참조가 깨질 수 있어 제외.
- 항상 ZIP으로 반환: 사용자가 HTML을 바로 열고 싶다는 요구에 불필요한 단계를 추가해
  기본값에서 제외. 전송 채널이 디렉터리를 지원하지 않을 때만 후속 확장으로 고려.

## 7. 플랫폼과 자동화 언어

**Decision**: MVP는 Windows 10/11 x64와 Windows PowerShell 5.1 이상을 대상으로 하고,
스크립트는 PowerShell 7에서도 동일하게 동작하도록 작성한다.

**Rationale**: 사용자가 `claat.exe`를 명시했고 Windows에는 PowerShell 5.1이 기본 제공돼
추가 런타임 설치 없이 다운로드, 해시 검증, 프로세스 실행을 수행할 수 있다.

**Alternatives considered**:

- Python/Node.js bootstrap: 추가 런타임 설치가 필요해 제외.
- 다중 OS를 동시에 지원: 자산 매트릭스와 테스트 범위를 늘리므로 Windows MVP 이후로 연기.

## 8. 검증 전략

**Decision**: 다운로드 로직은 네트워크와 파일 검증을 분리해 Pester 단위 테스트로
검증하고, 공식 바이너리를 사용하는 통합 테스트는 최소 fixture를 실제 HTML로 변환한다.

**Rationale**: 단위 테스트는 캐시 적중, 누락, 잘못된 해시, 중단된 다운로드, 재시도와
복구를 빠르게 검증한다. 통합 테스트는 CLaaT가 Markdown 메타데이터와 단계 제목을 실제
`index.html`로 내보내는지 확인한다.

**Alternatives considered**:

- mock만 사용: 실제 바이너리와 입력 형식의 불일치를 찾지 못해 제외.
- 모든 테스트에서 네트워크 사용: 느리고 불안정해 제외.

## Resolved Unknowns

모든 Technical Context 항목이 확정됐으며 남은 미결정 사항은 없다.
