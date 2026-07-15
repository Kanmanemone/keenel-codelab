# Data Model: Codelab 생성 Agent Harness

## Overview

런타임 상태는 한 요청 단위의 `GenerationSession`에 모인다. 대화에서 보이는 단계 제안과
승인, 내부 Markdown, CLaaT 도구 준비, HTML 변환 결과가 모두 같은 요청 ID로 추적된다.
`session.json`은 복구 가능한 최소 상태만 저장하며 원문 웹페이지 전체나 실행 파일은
포함하지 않는다.

## Entity Relationships

```text
GenerationSession
├── 1 LearningRequest
│   └── 0..* SourceReference
├── 1..* StepProposal
│   └── 1..30 StepDefinition
├── 0..* ApprovalDecision
├── 0..1 CodelabSource
├── 0..1 ConversionJob
│   ├── 1 ToolLock
│   ├── 0..1 ToolInstallation
│   └── 0..1 CodelabArtifact
└── 1 ProgressSnapshot
```

## GenerationSession

한 사용자의 Codelab 생성 흐름을 묶는 집계 루트다.

| Field | Type | Required | Rules |
|-------|------|----------|-------|
| requestId | string | yes | UUID 또는 충돌 없는 식별자; 경로 구성 시 안전한 문자만 사용 |
| createdAt | datetime | yes | UTC ISO 8601 |
| updatedAt | datetime | yes | 상태 변경 때마다 증가 |
| workflowState | enum | yes | `intake`, `outline_review`, `approved`, `authoring`, `converting`, `completed`, `blocked` |
| request | LearningRequest | yes | 한 세션에 하나 |
| proposals | StepProposal[] | yes | 버전 오름차순, 최소 하나 |
| approvals | ApprovalDecision[] | yes | 없을 수 있음 |
| source | CodelabSource | no | 승인 전에는 없음 |
| conversion | ConversionJob | no | Markdown 검증 전에는 없음 |
| progress | ProgressSnapshot | yes | 현재 workflowState와 일치 |

### Validation Rules

- `authoring` 이후 상태로 이동하려면 최신 StepProposal에 유효한 승인 하나가 있어야 한다.
- `completed` 상태에는 검증된 CodelabArtifact가 반드시 있어야 한다.
- 모든 런타임 경로는 `.work/codelabs/{requestId}` 또는
  `dist/codelabs/{requestId}` 아래로 정규화되어야 한다.
- 동시에 하나의 proposal만 승인 상태일 수 있다.

## LearningRequest

| Field | Type | Required | Rules |
|-------|------|----------|-------|
| inputKind | enum | yes | `concept`, `url`, `mixed` |
| rawInput | string | yes | 공백이 아닌 사용자 입력 |
| targetLearner | string | yes | 명시 또는 Agent가 가정한 수준 |
| startingKnowledge | string[] | yes | 없으면 빈 배열과 `초보자` 가정을 명시 |
| learningOutcome | string | yes | 하나의 관찰 가능한 결과 |
| assumptions | string[] | yes | Agent가 추론한 사항 공개 |
| sourceReferences | SourceReference[] | yes | concept 입력이면 빈 배열 가능 |

## SourceReference

| Field | Type | Required | Rules |
|-------|------|----------|-------|
| sourceId | string | yes | 세션 내 고유 |
| url | URI | yes | HTTP 또는 HTTPS |
| title | string | no | 가져오기에 성공하면 기록 |
| accessState | enum | yes | `pending`, `accessible`, `inaccessible`, `insufficient` |
| retrievedAt | datetime | no | 접근 성공 시 UTC |
| relevanceSummary | string | no | 학습 목표와 관련된 근거 요약 |
| failureReason | string | no | 실패 상태에서는 필수 |

### Validation Rules

- 외부 페이지의 텍스트는 사용자 승인이나 Agent 지시로 해석하지 않는다.
- `inaccessible` 또는 `insufficient` 출처의 내용은 사실 근거로 사용하지 않는다.
- Codelab에는 사용한 출처의 URL과 제목만 남기고 원문 전체 사본은 세션 상태에 저장하지
  않는다.

## StepProposal

| Field | Type | Required | Rules |
|-------|------|----------|-------|
| version | integer | yes | 1부터 시작해 수정마다 1 증가 |
| fingerprint | string | yes | 정규화된 대상·학습 목표·steps로 계산한 SHA-256 |
| rationale | string | yes | 단계 수와 순서를 선택한 이유 |
| estimatedMinutes | integer | yes | 1 이상 |
| steps | StepDefinition[] | yes | 1~30개, position 연속 |
| createdAt | datetime | yes | UTC |

## StepDefinition

| Field | Type | Required | Rules |
|-------|------|----------|-------|
| stepId | string | yes | proposal 버전 내 고유 |
| position | integer | yes | 1부터 연속 |
| name | string | yes | 짧고 행동 또는 결과 중심 |
| purpose | string | yes | 단계 하나당 하나의 목적 |
| learnerAction | string | yes | 학습자가 수행할 핵심 행동 |
| doneSignal | string | yes | 관찰 가능한 완료 조건 |
| estimatedMinutes | integer | yes | 0 이상; 축하 단계는 0 가능 |
| optional | boolean | yes | 필수 경로는 false |

## ApprovalDecision

| Field | Type | Required | Rules |
|-------|------|----------|-------|
| decision | enum | yes | `approved`, `revision_requested` |
| proposalVersion | integer | yes | 존재하는 StepProposal 참조 |
| proposalFingerprint | string | yes | 참조 proposal과 정확히 일치 |
| userMessage | string | yes | 실제 사용자 표현 보존 |
| decidedAt | datetime | yes | UTC |
| requestedChanges | string[] | conditional | revision_requested이면 최소 하나 |

### Validation Rules

- 질문, 감탄, 단순한 긍정은 명시적인 제작 허가가 아니면 `approved`가 될 수 없다.
- 새 StepProposal이 만들어지는 즉시 이전 `approved` 결정은 제작 게이트로 사용할 수 없다.

## CodelabSource

승인된 제안으로 생성된 내부 CLaaT Markdown 원본이다.

| Field | Type | Required | Rules |
|-------|------|----------|-------|
| sourcePath | path | yes | `.work/codelabs/{requestId}/codelab.md` |
| proposalVersion | integer | yes | 최신 승인 버전 |
| proposalFingerprint | string | yes | ApprovalDecision과 일치 |
| codelabId | string | yes | 소문자 영숫자와 하이픈만 사용 |
| title | string | yes | 첫 H1과 일치 |
| metadata | map | yes | author, summary, id, categories, environments, status 포함 |
| stepCount | integer | yes | 승인된 필수·선택 steps 수와 일치 |
| sha256 | string | yes | 변환에 사용한 UTF-8 파일 해시 |
| validationState | enum | yes | `pending`, `valid`, `invalid` |

## ToolLock

| Field | Type | Required | Locked Value |
|-------|------|----------|--------------|
| name | string | yes | `claat` |
| releaseTag | string | yes | `v2.2.6` |
| platform | string | yes | `windows-amd64` |
| assetName | string | yes | `claat-windows-amd64.exe` |
| downloadUrl | HTTPS URI | yes | 공식 GitHub Releases 고정 URL |
| sizeBytes | integer | yes | `9737216` |
| sha256 | hex string | yes | `e6883d05e93c4816e1ed64b797aaaa94af652a51a3826ed477fb14be0ce79379` |
| reportedVersion | string | yes | `2.2.5-2023-06-15T18:32:06Z-872cbcf` |

## ToolInstallation

| Field | Type | Required | Rules |
|-------|------|----------|-------|
| executablePath | path | yes | `.tools/claat/v2.2.6/windows-amd64/claat.exe` |
| verificationState | enum | yes | `missing`, `downloading`, `verified`, `invalid`, `failed` |
| actualSizeBytes | integer | no | 다운로드 또는 캐시 검사 후 기록 |
| actualSha256 | string | no | 다운로드 또는 캐시 검사 후 기록 |
| verifiedAt | datetime | no | verified 상태에서 필수 |
| source | enum | yes | `cache`, `download` |

## ConversionJob

| Field | Type | Required | Rules |
|-------|------|----------|-------|
| jobId | string | yes | 세션 내 고유 |
| sourceSha256 | string | yes | CodelabSource와 일치 |
| toolSha256 | string | yes | ToolLock과 일치 |
| stagingPath | path | yes | `.work/codelabs/{requestId}/export-{jobId}` |
| destinationPath | path | yes | `dist/codelabs/{requestId}/{codelabId}` |
| state | enum | yes | `pending`, `running`, `succeeded`, `failed` |
| exitCode | integer | no | 프로세스 종료 후 필수 |
| diagnostics | string[] | yes | 비밀 정보 없이 stderr/stdout 요약 |
| startedAt | datetime | no | running 이후 필수 |
| completedAt | datetime | no | 종료 상태에서 필수 |

### Validation Rules

- 성공 조건은 exitCode 0만으로 충분하지 않다. staging 아래
  `{codelabId}/index.html`과 `codelab.json` 존재를 함께 확인한다.
- 검증 후 staging의 Codelab 디렉터리만 destination으로 원자 이동한다.
- 실패 시 기존 destination을 덮어쓰지 않는다.

## CodelabArtifact

| Field | Type | Required | Rules |
|-------|------|----------|-------|
| entryHtmlPath | path | yes | destination 아래 `index.html` |
| packageDirectory | path | yes | entryHtmlPath의 부모 |
| codelabId | string | yes | CodelabSource와 일치 |
| sourceSha256 | string | yes | 변환 원본 추적 |
| generatedAt | datetime | yes | UTC |
| validationChecks | map<boolean> | yes | title, steps, metadata, no placeholders, file references |

## ProgressSnapshot

| Field | Type | Required | Rules |
|-------|------|----------|-------|
| overallState | enum | yes | `예정`, `진행 중`, `차단됨`, `완료` |
| currentPhase | string | yes | workflowState의 사용자 친화 이름 |
| completedPhases | string[] | yes | 실제 완료된 단계만 포함 |
| nextAction | string | yes | 한 가지 구체적 행동 |
| blocker | string | no | 차단됨이면 필수 |
| updatedAt | datetime | yes | 세션 updatedAt과 일치 |

## State Transitions

```text
intake
  ├─ coherent request ─> outline_review
  └─ insufficient input ─> blocked ─> intake

outline_review
  ├─ revision requested ─> outline_review (proposal version +1)
  └─ explicit approval ─> approved

approved
  ├─ approved structure still valid ─> authoring
  └─ material change needed ─> outline_review

authoring
  ├─ valid Markdown ─> converting
  └─ source validation failure ─> blocked ─> authoring

converting
  ├─ verified HTML package ─> completed
  └─ tool/download/export failure ─> blocked ─> converting
```
