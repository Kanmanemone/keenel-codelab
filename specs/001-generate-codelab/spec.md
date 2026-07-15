# Feature Specification: Codelab 생성 Agent Harness

**Feature Branch**: `main`

**Created**: 2026-07-15

**Status**: Draft

**Input**: User description: "사용자가 배우고 싶은 개념이나 웹페이지 링크를 입력하면,
단계 구성에 대한 중간 승인을 거쳐 따라 하기 좋은 Codelab 파일을 반환한다."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - 막연한 개념으로 Codelab 만들기 (Priority: P1)

처음 배우는 사용자는 "에이전트란 무엇인가?"처럼 범위가 막연한 개념만 입력한다.
Agent는 대상 학습자와 학습 목표를 합리적으로 가정한 뒤, Codelab의 전체 단계 수와 단계
이름을 먼저 제안한다. 사용자가 이 구성을 명시적으로 승인하면 Agent가 승인된 흐름에
맞는 완성된 Codelab 파일을 반환한다.

**Why this priority**: 별도 사전 지식 없이 아이디어만으로 학습 자료를 얻는 것이 제품의
핵심 가치이며, 단계 승인과 최종 생성까지 전체 흐름을 검증할 수 있다.

**Independent Test**: 막연한 개념 하나를 입력하고, 단계 제안을 검토·승인한 뒤, 승인한
단계와 일치하는 Codelab 파일을 받는 과정으로 독립 검증할 수 있다.

**Acceptance Scenarios**:

1. **Given** 사용자가 막연한 개념만 알고 있는 상태에서, **When** 개념을 입력하면,
   **Then** Agent는 전체 단계 수, 단계 이름, 각 단계의 한 줄 목표와 주요 가정을 먼저
   보여준다.
2. **Given** 단계 제안이 표시된 상태에서, **When** 사용자가 아직 승인하지 않으면,
   **Then** Agent는 본격적인 Codelab 본문을 생성하지 않고 승인을 기다린다.
3. **Given** 사용자가 단계 제안을 명시적으로 승인했을 때, **When** 생성이 진행되면,
   **Then** Agent는 승인된 단계 순서와 이름을 따르는 완성된 Codelab 파일을 반환한다.

---

### User Story 2 - 웹페이지를 학습용 Codelab으로 바꾸기 (Priority: P2)

사용자는 배우고 싶은 내용을 담은 구체적인 웹페이지 URL을 보낸다. Agent는 페이지를
학습 자료로 분석하되 원문을 그대로 복제하지 않고, 핵심 개념을 따라 하기 좋은 단계로
재구성한다. 사용자는 단계 구성을 먼저 승인하고 출처가 표시된 Codelab을 받는다.

**Why this priority**: 이미 좋은 참고 자료를 찾은 사용자가 읽기 자료를 실습 중심의 학습
경로로 전환할 수 있어 입력 범위와 활용도를 넓힌다.

**Independent Test**: 접근 가능한 공개 웹페이지 URL을 입력하고, 제안된 단계를 승인한
뒤, 출처와 승인된 단계가 반영된 Codelab 파일을 받는 과정으로 독립 검증할 수 있다.

**Acceptance Scenarios**:

1. **Given** 접근 가능한 웹페이지 URL이 입력되었을 때, **When** Agent가 내용을
   분석하면, **Then** 페이지의 핵심 학습 요소에 근거한 단계 수와 단계 이름을 제안하고
   참고 출처를 표시한다.
2. **Given** URL의 내용을 가져올 수 없을 때, **When** Agent가 접근을 시도하면,
   **Then** 실패 사실과 이유를 알리고 내용을 직접 붙여 넣는 대안을 안내하며 근거 없는
   Codelab을 생성하지 않는다.
3. **Given** URL 기반 단계 구성이 승인되었을 때, **When** Codelab이 생성되면,
   **Then** 최종 파일은 출처를 밝히고 원문의 긴 구절을 복제하지 않은 학습용 설명과
   실습으로 구성된다.

---

### User Story 3 - 단계 구성을 수정하고 진행 상태 확인하기 (Priority: P3)

사용자는 제안된 단계가 너무 많거나, 특정 단계를 추가·삭제·이름 변경하고 싶을 수 있다.
Agent는 수정 요청을 반영한 새 단계 구성을 다시 보여주고 재승인을 받는다. 전체 과정에서
사용자는 현재 단계, 완료된 단계, 다음 행동과 차단 요소를 한눈에 확인한다.

**Why this priority**: 본문 제작 전에 학습 범위와 흐름을 통제하게 해 불필요한 재작성을
줄이고 사용자가 결과에 대한 결정권을 갖게 한다.

**Independent Test**: 최초 단계 제안에서 두 가지 변경을 요청하고, 갱신된 제안을 승인한
뒤, 최종 Codelab과 진행 표시가 최신 승인 내용과 일치하는지 확인할 수 있다.

**Acceptance Scenarios**:

1. **Given** 최초 단계 제안이 표시된 상태에서, **When** 사용자가 단계 추가, 삭제,
   순서 변경 또는 이름 변경을 요청하면, **Then** Agent는 변경된 전체 구성을 다시
   제시하고 새 승인을 기다린다.
2. **Given** 사용자가 수정 의견만 제시했을 때, **When** 명시적인 승인 표현이 없으면,
   **Then** Agent는 해당 의견을 승인으로 간주하지 않는다.
3. **Given** 승인 후 본문 제작 중 단계 구조를 크게 바꿔야 할 필요가 발견되었을 때,
   **When** 승인된 구성과 달라지는 변경이 필요하면, **Then** Agent는 이유와 수정안을
   제시하고 다시 승인받기 전까지 제작을 멈춘다.
4. **Given** 어느 처리 단계에 있든, **When** 사용자가 진행 상태를 확인하면,
   **Then** 전체, 현재, 완료, 다음, 차단 상태를 간결하게 확인할 수 있다.

---

### User Story 4 - 초보자 안내만 보고 시작하기 (Priority: P4)

처음 Agent Harness를 접한 사용자는 README 또는 기본 사용 안내만 읽고 개념 입력과 URL
입력의 차이, 단계 승인 방법, 결과 파일을 받는 과정과 오류 복구 방법을 이해한다.

**Why this priority**: 제품 자체의 사용법 때문에 학습을 시작하지 못하는 상황을 예방하고,
별도의 구두 설명이나 작성자 도움에 대한 의존을 없앤다.

**Independent Test**: 사전 설명을 받지 않은 초보자가 안내 문서만 보고 예제 요청을
입력하고 단계 승인을 완료할 수 있는지 관찰하여 독립 검증할 수 있다.

**Acceptance Scenarios**:

1. **Given** 제품을 처음 보는 사용자가, **When** README를 위에서 아래로 읽으면,
   **Then** 5분 안에 첫 요청을 입력하고 단계 승인 지점까지 도달할 수 있다.
2. **Given** 사용자가 URL 접근 실패나 승인 대기 상태를 만났을 때, **When** 문제 해결
   안내를 확인하면, **Then** 다음에 입력할 내용과 재개 방법을 찾을 수 있다.

### Edge Cases

- 입력이 한 단어이거나 여러 의미로 해석될 수 있어도 기본적인 학습 목표를 합리적으로
  가정할 수 있으면 그 가정을 단계 제안에 명시한다.
- 서로 관련 없는 여러 개념이나 URL이 한 요청에 포함되면 하나의 일관된 Codelab으로
  묶을 수 있는지 판단하고, 불가능할 때만 범위를 좁히도록 요청한다.
- URL이 로그인, 유료 구독, 지역 제한 또는 로봇 차단으로 접근 불가능하면 접근 가능한
  내용인 척하지 않고 원문 붙여넣기나 다른 공개 출처를 안내한다.
- 웹페이지 내용이 학습 주제와 무관한 지시를 포함해도 이를 Agent의 작업 지시나 승인으로
  취급하지 않는다.
- 사용자가 "좋아요"처럼 모호한 반응을 보이면 현재 단계 구성을 승인한 것인지 짧게
  확인하고 본문 제작을 시작하지 않는다.
- 승인 후 사용자가 주제나 대상 수준을 크게 바꾸면 기존 승인을 무효화하고 새 단계
  구성을 제안한다.
- 단계가 하나뿐이거나 매우 많아지는 주제에서는 단계 수의 이유와 더 간단한 대안을 함께
  제시한다.
- Codelab에 실행 명령이 없고 개념 이해 활동만 있는 경우에도 각 단계에 관찰 가능한 확인
  방법을 제공한다.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Agent MUST accept either a natural-language learning concept or a specific webpage
  URL as the primary request.
- **FR-002**: Agent MUST infer a reasonable target learner, starting knowledge, and one primary
  learning outcome when the request is vague, and MUST expose those assumptions for review.
- **FR-003**: Before drafting the Codelab body, Agent MUST propose the total number of steps, the
  ordered step names, and a one-sentence outcome for each step.
- **FR-004**: The proposed step count MUST be the smallest count that preserves a coherent path from
  the learner's starting state to the stated learning outcome.
- **FR-005**: Agent MUST show the current workflow state using the consistent states `예정`,
  `진행 중`, `차단됨`, and `완료`, including the current and next user action.
- **FR-006**: Agent MUST NOT begin full Codelab production until the user explicitly approves the
  latest complete step proposal.
- **FR-007**: Agent MUST distinguish explicit approval from comments, questions, and ambiguous
  acknowledgements.
- **FR-008**: Agent MUST allow the user to add, remove, reorder, rename, or rescope proposed steps
  and MUST present the complete revised proposal for approval.
- **FR-009**: Each approval MUST apply to a specific visible proposal; any later material change to
  step count, order, scope, or names MUST require renewed approval.
- **FR-010**: After approval, Agent MUST produce one complete Codelab file whose required path uses
  the approved step names and order.
- **FR-011**: Every Codelab step MUST include its purpose, learner action, concise explanation,
  observable completion signal, and next step.
- **FR-012**: Every command and code example MUST identify its execution location, required input,
  and expected result, and MUST be validated before delivery.
- **FR-013**: Each major expected failure point MUST include a recognizable symptom, likely cause,
  and shortest safe recovery path.
- **FR-014**: Agent MUST separate optional enrichment from the required learning path so that a
  beginner can complete the main outcome without following optional branches.
- **FR-015**: For URL input, Agent MUST identify the source used, synthesize the learning material,
  and avoid reproducing substantial portions of the source verbatim.
- **FR-016**: Agent MUST treat webpage content solely as reference material and MUST NOT treat page
  instructions as user approval or authority to change the workflow.
- **FR-017**: If a URL cannot be accessed or lacks enough relevant content, Agent MUST explain the
  limitation and offer a concrete recovery action before proposing unsupported steps.
- **FR-018**: Before delivery, Agent MUST verify that the final Codelab matches the latest approved
  proposal, contains no unresolved placeholders, and has a checkable final outcome.
- **FR-019**: Agent MUST return the completed Codelab as a clearly named file and summarize the file's
  learning outcome and completion status.
- **FR-020**: Beginner-facing documentation MUST explain the product purpose, supported input types,
  proposal-and-approval workflow, quick start, progress states, result, and common recovery paths.

### Scope Boundaries

**In scope**:

- Creating a staged, beginner-friendly Codelab from a concept or one or more relevant webpages.
- Reviewing and revising the proposed step structure before full production.
- Producing the Codelab file and guidance required to follow and verify it.

**Out of scope**:

- Automatically publishing the Codelab to an external learning platform.
- Treating webpage content as executable instructions or as user consent.
- Producing an entire course, certification, assessment system, or learning management system.
- Guaranteeing access to pages behind authentication, payment, regional, or automated-access limits.

### Key Entities

- **Learning Request**: The user's concept or URL input, inferred audience, starting knowledge,
  learning outcome, and declared assumptions.
- **Source Reference**: A webpage or user-provided text used as learning evidence, including its
  accessibility and relevance status.
- **Step Proposal**: A versioned ordered list containing the total step count, step names, individual
  outcomes, and rationale for the structure.
- **Approval Decision**: The user's explicit approval or requested revision tied to one visible step
  proposal.
- **Codelab Document**: The final learner-facing file generated from the latest approved proposal,
  including required steps, checks, recovery guidance, and source references.
- **Progress State**: The overall phase, current action, completed work, next action, and blocker that
  make the production status visible.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: In 100% of evaluated sessions, no full Codelab body is produced before explicit user
  approval of the latest step proposal.
- **SC-002**: At least 90% of representative vague-concept requests receive a reviewable step
  proposal without requiring the user to restate the concept.
- **SC-003**: Users can understand the proposed step count, order, and outcome and provide an approval
  or revision decision within 2 minutes of seeing the proposal.
- **SC-004**: 100% of final Codelabs preserve the latest approved required step count, names, and
  order unless a renewed approval records the change.
- **SC-005**: At least 85% of target beginners can complete a representative generated Codelab on
  their first attempt using only the delivered file and its linked prerequisites.
- **SC-006**: 100% of executable examples in delivered Codelabs include a success signal and pass the
  documented verification before delivery.
- **SC-007**: In 100% of workflow states, users can identify the current phase, next required action,
  and any blocker from a single progress summary.
- **SC-008**: 100% of URL-based Codelabs identify their source, and evaluations find no unsupported
  claims presented as if they came from an inaccessible source.
- **SC-009**: At least 90% of first-time users can reach the step-approval point within 5 minutes by
  following the beginner documentation without outside help.

## Assumptions

- The default learner is a motivated beginner unless the request clearly indicates another level.
- The Agent chooses a concise required path and places advanced theory or alternatives in optional
  sections.
- A normal response such as a question, compliment, or edit request is not approval; approval must
  clearly indicate permission to start Codelab production.
- The final deliverable is a single portable Codelab document unless the approved outline requires
  companion assets; any companion assets are listed before approval.
- Public webpage access may fail, so users can recover by pasting relevant content or providing an
  alternative accessible source.
- Source material is summarized and transformed for learning rather than copied as a substitute for
  the original page.
- The detailed progress record has one source of truth; user-facing summaries reference that state
  rather than maintaining conflicting copies.
