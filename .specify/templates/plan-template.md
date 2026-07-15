# Implementation Plan: [FEATURE]

**Branch**: `[###-feature-name]` | **Date**: [DATE] | **Spec**: [link]

**Input**: Feature specification from `/specs/[###-feature-name]/spec.md`

**Note**: This template is filled in by the `/speckit-plan` command; its definition describes the execution workflow.

## Summary

[Extract from feature spec: primary requirement + technical approach from research]

## Progress Overview

<!-- Keep this summary current. tasks.md is the source of truth for task-level status. -->

**Current Phase**: [phase name and number]

**Current Outcome**: [what is being completed now]

**Next Action**: [single next action]

**Blockers**: [None, or blocker with owner and unblock condition]

| Phase | Outcome | Entry Condition | Done Condition | Status |
|-------|---------|-----------------|----------------|--------|
| [1. Phase name] | [observable result] | [required starting state] | [verification] | 예정 |
| [2. Phase name] | [observable result] | [required prior result] | [verification] | 예정 |

## Technical Context

<!--
  ACTION REQUIRED: Replace the content in this section with the technical details
  for the project. The structure here is presented in advisory capacity to guide
  the iteration process.
-->

**Language/Version**: [e.g., Python 3.11, Swift 5.9, Rust 1.75 or NEEDS CLARIFICATION]

**Primary Dependencies**: [e.g., FastAPI, UIKit, LLVM or NEEDS CLARIFICATION]

**Storage**: [if applicable, e.g., PostgreSQL, CoreData, files or N/A]

**Testing**: [e.g., pytest, XCTest, cargo test or NEEDS CLARIFICATION]

**Target Platform**: [e.g., Linux server, iOS 15+, WASM or NEEDS CLARIFICATION]

**Project Type**: [e.g., library/cli/web-service/mobile-app/compiler/desktop-app or NEEDS CLARIFICATION]

**Performance Goals**: [domain-specific, e.g., 1000 req/s, 10k lines/sec, 60 fps or NEEDS CLARIFICATION]

**Constraints**: [domain-specific, e.g., <200ms p95, <100MB memory, offline-capable or NEEDS CLARIFICATION]

**Scale/Scope**: [domain-specific, e.g., 10k users, 1M LOC, 50 screens or NEEDS CLARIFICATION]

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

- **학습자 여정**: 대상 학습자, 시작 지식, 핵심 학습 결과와 완료 상태가 정의되어 있는가?
- **진행 가시성**: 전체 단계, 현재 단계, 완료 조건, 다음 행동과 차단 요소가 한눈에 보이며
  `tasks.md`가 상세 상태의 기준으로 지정되어 있는가?
- **한 단계, 한 목적**: 필수 경로가 목적별 단계로 나뉘고 각 단계에 행동과 확인 신호가
  있는가?
- **실행 가능성**: 모든 명령과 코드를 깨끗한 시작 상태에서 검증할 방법과 실행 위치가
  정의되어 있는가?
- **초보자 문서**: README의 목적, 대상, 준비, 빠른 시작, 구조, 검증, 문제 해결, 현재
  상태와 다음 단계가 계획되어 있는가?
- **가벼움과 복구**: 각 의존성이 필요하며 주요 실패 지점에 안전한 복구 절차가 있는가?

위 항목의 위반은 아래 Complexity Tracking에 학습자 영향과 더 단순한 대안을 채택하지
못한 이유를 기록해야 한다.

## Project Structure

### Documentation (this feature)

```text
specs/[###-feature]/
├── plan.md              # This file (/speckit-plan command output)
├── research.md          # Phase 0 output (/speckit-plan command)
├── data-model.md        # Phase 1 output (/speckit-plan command)
├── quickstart.md        # Phase 1 output (/speckit-plan command)
├── contracts/           # Phase 1 output (/speckit-plan command)
└── tasks.md             # Phase 2 output (/speckit-tasks command - NOT created by /speckit-plan)
```

### Source Code (repository root)
<!--
  ACTION REQUIRED: Replace the placeholder tree below with the concrete layout
  for this feature. Delete unused options and expand the chosen structure with
  real paths (e.g., apps/admin, packages/something). The delivered plan must
  not include Option labels.
-->

```text
# [REMOVE IF UNUSED] Option 1: Single project (DEFAULT)
src/
├── models/
├── services/
├── cli/
└── lib/

tests/
├── contract/
├── integration/
└── unit/

# [REMOVE IF UNUSED] Option 2: Web application (when "frontend" + "backend" detected)
backend/
├── src/
│   ├── models/
│   ├── services/
│   └── api/
└── tests/

frontend/
├── src/
│   ├── components/
│   ├── pages/
│   └── services/
└── tests/

# [REMOVE IF UNUSED] Option 3: Mobile + API (when "iOS/Android" detected)
api/
└── [same as backend above]

ios/ or android/
└── [platform-specific structure: feature modules, UI flows, platform tests]
```

**Structure Decision**: [Document the selected structure and reference the real
directories captured above]

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| [e.g., 4th project] | [current need] | [why 3 projects insufficient] |
| [e.g., Repository pattern] | [specific problem] | [why direct DB access insufficient] |
