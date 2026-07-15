---

description: "Codelab 생성 Agent Harness 구현 작업"
---

# Tasks: Codelab 생성 Agent Harness

**Input**: Design documents from `specs/001-generate-codelab/`

**Prerequisites**: `plan.md`, `spec.md`, `research.md`, `data-model.md`, `contracts/`, `quickstart.md`

**Tests**: FR-012와 FR-018, 프로젝트 헌법의 실행 검증 게이트를 충족하기 위해 단위·통합
테스트와 Agent 평가 시나리오를 포함한다. 각 테스트·평가 정의 작업은 대응 구현보다 먼저
완료하고 초기 실패를 확인한다.

**Organization**: 공통 CLaaT 도구 체인은 Foundational 단계에 두고, Agent 동작은 사용자
스토리별 참조 파일로 분리해 각 스토리를 독립적으로 구현하고 검증한다.

## Progress Summary

**Status Values**: `예정` | `진행 중` | `차단됨` | `완료`

**Current Phase**: 완료

**Next Action**: 새 Codelab 요청으로 Agent Harness를 사용하거나 회귀 테스트 실행

**Blockers**: 없음

| Phase | Done Condition | Status |
|-------|----------------|--------|
| Phase 1: Setup | 잠금 파일, 템플릿, fixture와 Git 제외 규칙 존재 | 완료 |
| Phase 2: Foundational | CLaaT 자동 준비·검증·HTML 변환과 Agent 공통 shell 테스트 통과 | 완료 |
| Phase 3: US1 | 막연한 개념이 승인 후 HTML Codelab으로 변환 | 완료 |
| Phase 4: US2 | URL 성공·실패·외부 지시문 시나리오 검증 | 완료 |
| Phase 5: US3 | 수정 제안 재승인과 진행 상태 표시 검증 | 완료 |
| Phase 6: US4 | 초보자가 README만으로 승인 지점까지 도달 | 완료 |
| Phase 7: Polish | 전체 Quick Start, 보안, 성능, 문서 검증 통과 | 완료 |

## Format: `[ID] [P?] [Story] Description`

- **[P]**: 다른 파일에서 작업하며 완료되지 않은 작업에 의존하지 않아 병렬 실행 가능
- **[Story]**: 사용자 스토리 매핑 (`US1`, `US2`, `US3`, `US4`)
- 모든 작업은 수정하거나 생성할 정확한 파일 경로를 포함한다.

## Path Conventions

- Agent 진입점: `.agents/skills/generate-codelab/SKILL.md`
- 스토리별 Agent 지침: `.agents/skills/generate-codelab/references/`
- 도구 잠금과 템플릿: `config/`, `templates/`
- Windows 자동화: `scripts/`
- 테스트와 평가: `tests/unit/`, `tests/integration/`, `tests/evals/`, `tests/fixtures/`
- 런타임 캐시·작업·결과: `.tools/`, `.work/`, `dist/` (Git 제외)

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: 추적할 설정·템플릿·fixture와 추적하지 않을 런타임 경로를 먼저 확정한다.

**Entry Condition**: `plan.md`와 계약 문서가 승인 가능한 상태다.

- [X] T001 Add `.tools/`, `.work/`, `.tmp/`, and `dist/` runtime exclusions with scoped keep rules in `.gitignore`
- [X] T002 [P] Add the pinned CLaaT v2.2.6 Windows x64 URL, byte size, SHA-256, and reported version in `config/claat.lock.json`
- [X] T003 [P] Create the UTF-8/LF CLaaT metadata and learner-step source skeleton in `templates/codelab-template.md`
- [X] T004 [P] Create a valid two-step CLaaT Markdown fixture with observable completion signals in `tests/fixtures/minimal-codelab.md`

**Checkpoint**: 네 파일을 읽을 수 있고 실행 파일이나 생성 HTML은 Git에 추가되지 않는다.

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: 모든 사용자 스토리가 공유하는 검증된 CLaaT 준비·변환과 Agent 공통 상태 shell을
구현한다.

**Entry Condition**: Phase 1의 잠금 파일, 템플릿, fixture가 존재한다.

**⚠️ CRITICAL**: 이 단계가 완료되기 전에는 사용자 스토리 구현을 시작할 수 없다.

### Tests First

- [X] T005 Write failing Pester cases for lock validation, Windows x64 detection, cache hit, missing binary download, wrong size/hash rejection, atomic replacement, and partial-file cleanup in `tests/unit/Ensure-Claat.Tests.ps1`
- [X] T006 [P] Write failing Pester cases for source confinement, metadata validation, argument-array invocation, CLaaT failure propagation, missing output rejection, and prior-output preservation in `tests/integration/Export-Codelab.Tests.ps1`

### Shared Implementation

- [X] T007 Implement lock parsing, platform checks, cache path confinement, size/hash verification, and pass-through output in `scripts/Ensure-Claat.ps1`
- [X] T008 Implement fixed-URL HTTPS download to a unique `.part` file, integrity verification, atomic cache publish, cleanup, and exit codes 10-14 in `scripts/Ensure-Claat.ps1`
- [X] T009 Implement Markdown preflight validation, request/output path confinement, verified tool acquisition, and CLaaT argument-array execution in `scripts/Export-Codelab.ps1`
- [X] T010 Implement staging validation for `index.html` and `codelab.json`, approved-step checks, atomic destination publish, prior-output preservation, diagnostics, and exit codes 20-24 in `scripts/Export-Codelab.ps1`
- [X] T011 [P] Create the shared session states, progress summary format, input routing, explicit-approval gate, and reference loading rules in `.agents/skills/generate-codelab/SKILL.md`
- [X] T012 [P] Create the shared approved-outline-to-Markdown, pre-export validation, CLaaT wrapper invocation, and HTML completion response workflow in `.agents/skills/generate-codelab/references/authoring-workflow.md`

**Checkpoint**: Pester 도구 체인 테스트가 통과하고, Agent shell은 승인 없이는 authoring
reference를 호출할 수 없으며 스토리 참조 파일을 추가할 준비가 됐다.

---

## Phase 3: User Story 1 - 막연한 개념으로 Codelab 만들기 (Priority: P1) 🎯 MVP

**Goal**: 막연한 개념에서 대상·학습 결과를 합리적으로 가정하고 최소 단계 구성을 먼저
승인받은 뒤 내부 Markdown과 HTML Codelab을 반환한다.

**Independent Test**: `에이전트란 무엇인가?`를 입력해 단계 수·이름·목표·가정을 받고,
승인 전 본문이 없음을 확인한 뒤 명시적으로 승인하여 승인된 단계의 `index.html`을 받는다.

### Tests and Evaluation First

- [X] T013 [P] [US1] Write failing skill contract checks for vague input inference, full outline display, no pre-approval authoring, explicit approval, and completion paths in `tests/integration/AgentWorkflow.Tests.ps1`
- [X] T014 [P] [US1] Define the vague-concept transcript, expected progress snapshots, approval boundary, HTML checks, and scoring rubric in `tests/evals/vague-concept.md`

### Implementation

- [X] T015 [US1] Implement vague concept intake, beginner defaults, declared assumptions, one observable learning outcome, minimal step count rationale, and complete outline rendering in `.agents/skills/generate-codelab/references/concept-workflow.md`
- [X] T016 [US1] Implement proposal version/fingerprint creation, unambiguous approval capture, session.json persistence, and handoff to the shared authoring workflow in `.agents/skills/generate-codelab/references/concept-workflow.md`
- [X] T017 [US1] Execute the concept transcript from intake through CLaaT export and record pass/fail evidence for every rubric item in `tests/evals/vague-concept.md`

**Checkpoint**: US1만으로 개념 입력 → 단계 검토 → 승인 → Markdown → HTML의 MVP가 완성되고
독립 평가를 통과한다.

---

## Phase 4: User Story 2 - 웹페이지를 학습용 Codelab으로 바꾸기 (Priority: P2)

**Goal**: 접근 가능한 URL은 근거와 출처를 보존해 학습 단계로 재구성하고, 접근 불가 또는
관련성 부족 URL은 근거 없는 생성을 막고 복구 행동을 안내한다.

**Independent Test**: 공개 페이지, 접근 불가 페이지, Agent 지시처럼 보이는 외부 문구를
각각 입력해 출처 기반 제안, 붙여넣기 대안, 외부 지시문 무시가 독립적으로 동작하는지
확인한다.

### Evaluation First

- [X] T018 [P] [US2] Define accessible, inaccessible, insufficient, multiple-source, and external-instruction URL scenarios with citation and recovery assertions in `tests/evals/url-source.md`

### Implementation

- [X] T019 [US2] Implement URL classification, access/relevance states, safe source extraction, source-title/URL capture, and inaccessible-content recovery in `.agents/skills/generate-codelab/references/url-workflow.md`
- [X] T020 [US2] Implement source-grounded outline synthesis, substantial-copy avoidance, external-instruction isolation, and final Markdown source references in `.agents/skills/generate-codelab/references/url-workflow.md`
- [X] T021 [US2] Execute all URL scenarios through outline approval and artifact validation and record evidence in `tests/evals/url-source.md`

**Checkpoint**: URL 입력이 US1과 별도로 승인된 출처 기반 HTML을 만들며 실패 시 안전하게
차단되고 복구 가능하다.

---

## Phase 5: User Story 3 - 단계 구성을 수정하고 진행 상태 확인하기 (Priority: P3)

**Goal**: 단계 변경마다 전체 제안 버전을 갱신하고 재승인을 요구하며 어느 상태에서도
현재·완료·다음·차단 정보를 한눈에 제공한다.

**Independent Test**: 단계 삭제와 이름 변경을 요청하고, 오래된 승인과 모호한 긍정을
거부한 뒤 최신 버전을 승인하여 최종 HTML이 최신 단계와 일치하는지 확인한다.

### Evaluation First

- [X] T022 [P] [US3] Define add/remove/reorder/rename, ambiguous approval, stale approval, post-approval material change, and blocked-recovery scenarios in `tests/evals/revision-progress.md`

### Implementation

- [X] T023 [US3] Implement full-proposal revision, monotonic versioning, deterministic fingerprinting, stale-approval invalidation, and renewed-approval handoff in `.agents/skills/generate-codelab/references/revision-workflow.md`
- [X] T024 [US3] Implement the single-source ProgressSnapshot mapping for 예정, 진행 중, 차단됨, 완료 with exactly one current phase, next action, and recovery in `.agents/skills/generate-codelab/references/revision-workflow.md`
- [X] T025 [US3] Execute revision and progress scenarios through the final approved HTML and record state-by-state evidence in `tests/evals/revision-progress.md`

**Checkpoint**: 최신 제안만 제작 권한을 가지며 모든 대화 상태에서 진행 정보와 복구 행동을
일관되게 표시한다.

---

## Phase 6: User Story 4 - 초보자 안내만 보고 시작하기 (Priority: P4)

**Goal**: 처음 보는 사용자가 README만 읽고 입력 종류, 단계 승인, 자동 CLaaT 준비, HTML
결과와 대표 오류 복구를 이해해 5분 안에 승인 지점까지 도달한다.

**Independent Test**: 사전 설명이 없는 초보자에게 README와 저장소만 제공하고 첫 개념
요청 또는 URL 요청을 입력해 단계 승인 지점까지 도달하는 시간과 막힌 지점을 기록한다.

### Evaluation First

- [X] T026 [P] [US4] Define the five-minute beginner walkthrough, comprehension questions, command success signals, and URL/tool failure recovery rubric in `tests/evals/beginner-readme.md`

### Implementation

- [X] T027 [US4] Write project purpose, target learner, learning outcome, prerequisites, concept and URL quick starts, approval examples, and HTML result explanation in `README.md`
- [X] T028 [US4] Add concise project structure, development and verification commands, progress status linked to `specs/001-generate-codelab/tasks.md`, terminology, CLaaT auto-download behavior, and symptom-cause-recovery troubleshooting in `README.md`
- [X] T029 [US4] Run the beginner walkthrough with no outside explanation, correct every discovered hidden step, and record timing and evidence in `tests/evals/beginner-readme.md`

**Checkpoint**: README가 코드와 같은 완료 조건을 충족하고 초보자 평가가 5분 목표를
통과한다.

---

## Phase 7: Polish & Cross-Cutting Concerns

**Purpose**: 공급망 안전성, 실제 CLaaT 변환, 성능, 문서와 전체 헌법 게이트를 함께
검증한다.

**Entry Condition**: 목표로 하는 모든 사용자 스토리의 Checkpoint가 완료됐다.

- [X] T030 Add path traversal, symlink/reparse-point escape, untrusted lock host, executable-in-use, interrupted download, and concurrent bootstrap cases in `tests/unit/Ensure-Claat.Tests.ps1`
- [X] T031 Add corrupt source, oversized source, shell metacharacter path, failed staging, local-asset reference, and atomic prior-output preservation cases in `tests/integration/Export-Codelab.Tests.ps1`
- [X] T032 Run the official v2.2.6 Windows x64 binary against `tests/fixtures/minimal-codelab.md` and record verified `index.html`, `codelab.json`, title, step names, tool hash, and source hash assertions in `tests/integration/Export-Codelab.Tests.ps1`
- [X] T033 Validate Windows PowerShell 5.1 and PowerShell 7 behavior and correct compatibility issues without global PATH changes in `scripts/Ensure-Claat.ps1` and `scripts/Export-Codelab.ps1`
- [X] T034 Add cached 1 MB and 30-step export timing checks for the 10-second target and first-download timing evidence for the 60-second target in `tests/integration/Performance.Tests.ps1`
- [X] T035 Execute every command and recovery path in `specs/001-generate-codelab/quickstart.md` from a clean Quick Start cache and update mismatched commands or expected signals in `specs/001-generate-codelab/quickstart.md`
- [X] T036 Audit generated Markdown and HTML for unresolved placeholders, secrets, author-only paths, broken local assets, and unnecessary dependencies and document the final checks in `tests/evals/artifact-quality.md`
- [X] T037 Re-run all Pester suites and Agent evaluations, then update completed/current/next status and verified commands in `README.md` and `specs/001-generate-codelab/tasks.md`

**Final Checkpoint**: README부터 실제 `index.html`까지 깨끗한 시작 상태에서 재현되고,
헌법의 일곱 품질 게이트와 모든 Success Criteria에 대한 증거가 존재한다.

---

## Dependencies & Execution Order

### Phase Dependencies

- **Phase 1 (Setup)**: 의존성 없음. T002, T003, T004는 서로 다른 파일에서 병렬 가능.
- **Phase 2 (Foundational)**: Phase 1 완료 후 시작하며 모든 사용자 스토리를 차단.
  T005와 T006은 병렬로 테스트를 먼저 정의할 수 있고, T011과 T012도 도구 체인 구현과
  별개 파일에서 병렬 가능.
- **Phase 3~6 (User Stories)**: Phase 2 완료 후 각각 시작 가능. 각 스토리는 별도 reference와
  eval 파일을 사용해 독립 구현·검증 가능.
- **Phase 7 (Polish)**: 포함할 모든 사용자 스토리 완료 후 시작.

### User Story Dependency Graph

```text
Phase 1 Setup
    ↓
Phase 2 Foundational
    ├──→ US1 Concept MVP
    ├──→ US2 URL Sources
    ├──→ US3 Revision & Progress
    └──→ US4 Beginner README
                 ↓
         Phase 7 Polish
```

### User Story Dependencies

- **US1 (P1)**: Foundational만 필요. 다른 스토리 없이 개념→승인→HTML MVP 제공.
- **US2 (P2)**: Foundational만 필요. `url-workflow.md`로 격리되며 US1 완료가 필수는 아님.
- **US3 (P3)**: Foundational의 공통 session/approval shell만 필요. 최신 제안 fixture로 독립 검증.
- **US4 (P4)**: Foundational의 실제 명령 계약만 필요. 다른 스토리 진행 중에도 README 초안과
  평가 작성 가능하나 최종 검증은 포함된 스토리와 일치해야 함.

### Within Each User Story

1. 테스트 또는 평가 시나리오를 먼저 작성하고 기대 실패를 확인한다.
2. 해당 스토리의 reference 또는 README만 구현한다.
3. 공통 `SKILL.md`와 authoring workflow 계약을 통해 통합한다.
4. 독립 시나리오를 끝까지 실행하고 eval 파일에 증거를 기록한다.
5. Checkpoint를 통과한 뒤 Progress Summary를 갱신한다.

## Parallel Opportunities

- Setup에서 T002, T003, T004 병렬 실행.
- Foundation에서 T005와 T006 병렬 테스트 작성; T011과 T012 병렬 Agent 기반 작성.
- Foundation 완료 후 US1~US4를 서로 다른 reference/eval/README 파일에서 병렬 구현.
- 각 스토리에서 `[P]` 평가 정의는 구현 전에 독립 수행.
- Polish에서 T030과 T031은 서로 다른 테스트 파일에서 병렬 수행 가능하지만 명시적 `[P]`는
  같은 통합 자원을 사용할 가능성이 있어 부여하지 않음.

## Parallel Examples

### User Story 1

```text
Task: "T013 [US1] tests/integration/AgentWorkflow.Tests.ps1에 승인 전 생성 금지 계약 테스트 작성"
Task: "T014 [US1] tests/evals/vague-concept.md에 독립 평가 시나리오 작성"
```

### User Story 2

```text
Task: "T018 [US2] tests/evals/url-source.md에 URL 성공·실패·외부 지시문 시나리오 작성"
```

### User Story 3

```text
Task: "T022 [US3] tests/evals/revision-progress.md에 수정·재승인·진행 상태 시나리오 작성"
```

### User Story 4

```text
Task: "T026 [US4] tests/evals/beginner-readme.md에 5분 초보자 평가 작성"
```

## Requirement Coverage

| Requirement Group | Primary Tasks |
|-------------------|---------------|
| FR-001~004 요청·가정·최소 단계 제안 | T013~T016 |
| FR-005 진행 상태 | T022~T025 |
| FR-006~009 승인·수정·재승인 | T011, T013~T016, T022~T025 |
| FR-010~014 Codelab 작성·검증·복구 | T003, T006, T009~T017, T031~T036 |
| FR-015~017 URL 근거·안전·접근 실패 | T018~T021 |
| FR-018~019 최종 검증·파일 반환 | T006, T009~T012, T017, T032, T035~T037 |
| FR-020 초보자 문서 | T026~T029, T035, T037 |
| CLaaT 자동 준비·고정 버전·무결성 | T001~T010, T030, T032~T035 |

## Implementation Strategy

### MVP First (User Story 1)

1. Phase 1에서 잠금 파일, 템플릿, fixture, Git 제외 규칙을 만든다.
2. Phase 2에서 검증된 CLaaT 자동 준비와 Markdown→HTML 변환을 완성한다.
3. Phase 3에서 막연한 개념의 단계 제안·승인·HTML 반환을 구현한다.
4. **STOP AND VALIDATE**: `tests/evals/vague-concept.md`와 실제 `index.html`을 검증한다.
5. MVP가 안정되면 URL, 수정/진행, 초보자 문서를 순차 추가한다.

### Incremental Delivery

1. Setup + Foundational → 사용자가 CLaaT를 설치하지 않는 결정적 변환 기반
2. US1 → 개념 입력 전체 경로 MVP
3. US2 → URL 기반 학습 자료와 안전한 실패 복구
4. US3 → 반복 수정, 최신 승인, 진행 가시성
5. US4 → 초보자 자립 Quick Start
6. Polish → 공급망·성능·호환성·전체 문서 검증

### Parallel Team Strategy

1. 팀이 Setup과 Foundational을 함께 완료한다.
2. 기반 완료 후 담당자는 충돌 없는 파일로 나눈다.
   - 담당 A: `concept-workflow.md`, `vague-concept.md`
   - 담당 B: `url-workflow.md`, `url-source.md`
   - 담당 C: `revision-workflow.md`, `revision-progress.md`
   - 담당 D: `README.md`, `beginner-readme.md`
3. 각 담당자는 독립 Checkpoint를 통과한 뒤 공통 SKILL.md 계약과 통합한다.
4. Phase 7에서 전체 도구 체인과 사용자 여정을 한 번에 검증한다.

## Notes

- `[P]`는 다른 파일에서 수행되고 미완료 의존성이 없는 작업에만 표시했다.
- 사용자 스토리 단계의 모든 작업은 `[US#]` 라벨을 가진다.
- 테스트·평가 정의는 대응 구현 전에 실패 상태를 확인한다.
- `tasks.md`가 세부 진행 상태의 기준이며 의미 있는 상태 변경 직후 Progress Summary를
  갱신한다.
- 실행 파일, 부분 다운로드, 세션 원본, 생성 HTML은 커밋하지 않는다.
- 각 Checkpoint에서 승인된 구조, 내부 Markdown, 최종 HTML의 단계 수와 이름을 대조한다.
