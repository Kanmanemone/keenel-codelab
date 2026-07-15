# Contract: Agent Conversation Workflow

## Purpose

개념 또는 URL 입력부터 승인된 Codelab HTML 반환까지 Agent와 사용자가 주고받는 상태와
필수 메시지 요소를 정의한다.

## Input Contract

Agent는 다음 중 하나를 받는다.

| Kind | Required Content | Example Shape |
|------|------------------|---------------|
| concept | 배우고 싶은 개념을 설명하는 비어 있지 않은 텍스트 | `에이전트의 tool calling을 배우고 싶어` |
| url | 하나 이상의 HTTP/HTTPS URL | `https://example.com/topic` |
| mixed | 개념 설명과 관련 URL | `이 문서로 상태 머신을 배우고 싶어: {URL}` |

막연한 입력은 오류가 아니다. Agent는 합리적인 초보자 수준과 학습 결과를 가정해 제안에
공개한다. 일관된 학습 결과를 만들 수 없을 때만 하나의 짧은 범위 질문으로 차단을 해소한다.

## Progress Contract

각 의미 있는 응답은 다음 다섯 요소를 짧게 제공한다.

```text
전체 상태: 예정 | 진행 중 | 차단됨 | 완료
현재 단계: {phase}
완료: {completed phases or 없음}
다음 행동: {one concrete action}
차단 요소: 없음 | {reason and recovery}
```

세부 상태의 기준은 세션의 ProgressSnapshot 하나이며 다른 메시지는 이를 복사해 별도
상태로 관리하지 않는다.

## Step Proposal Contract

본문을 만들기 전에 반드시 아래 순서로 전체 제안을 한 번에 표시한다.

```text
대상 학습자: {learner}
시작 지식: {assumptions}
학습 결과: {one observable outcome}
예상 시간: {minutes}
단계 수: {count}

1. {step name} — {one-sentence purpose} — 완료: {done signal}
2. ...

구성 이유: {why this count and order are the smallest coherent path}
제안 버전: {version}
```

제안 끝에는 사용자가 승인하거나 수정할 수 있음을 명확히 안내한다. Agent는 승인 대기
상태에서 Codelab 본문, 전체 코드 블록 또는 완성된 HTML을 생성하지 않는다.

## Approval Contract

다음 조건을 모두 충족할 때만 승인으로 기록한다.

1. 사용자가 본격적인 제작 시작을 명시적으로 허용한다.
2. 최신 제안 버전을 식별할 수 있다.
3. 같은 메시지에 단계 변경 요청이 없다.

`승인`, `이 구성으로 만들어줘`, `이 단계대로 진행해줘`는 승인 후보가 된다. `좋아요`,
`괜찮네요`, 질문, 칭찬, 일부 단계에 대한 의견은 단독으로 승인 처리하지 않는다. 모호하면
한 문장으로 승인 여부를 확인한다.

## Revision Contract

단계 추가, 삭제, 이름 변경, 순서 변경, 대상 수준 또는 학습 결과 변경은 새 proposal
버전을 만든다. Agent는 변경 부분만 보여주지 않고 전체 제안을 다시 표시한다. 새 버전이
생기면 이전 승인은 제작 권한으로 사용할 수 없다.

## Authoring and Conversion Contract

승인 후 Agent는 다음 순서를 지킨다.

1. 승인 버전과 fingerprint를 세션에 기록한다.
2. `codelab-markdown.md` 계약에 맞는 내부 `codelab.md`를 작성한다.
3. Markdown의 단계 수·이름·메타데이터·플레이스홀더를 검증한다.
4. `claat-toolchain.md` 계약으로 실행 파일을 준비한다.
5. HTML을 staging에 변환하고 구조를 검증한다.
6. 성공한 패키지만 `dist/codelabs/{request-id}/{codelab-id}`로 이동한다.

단계 구조에 실질적인 변경이 필요하면 2번을 진행하지 않고 outline_review로 돌아간다.

## Completion Contract

성공 응답에는 다음을 포함한다.

- 상태 `완료`
- 학습 결과 한 줄 요약
- 기본 진입 파일 `dist/codelabs/{request-id}/{codelab-id}/index.html`
- 함께 보존해야 할 패키지 디렉터리
- 내부 Markdown 경로
- 사용한 StepProposal 버전
- 브라우저에서 확인할 최종 신호

실패 응답은 상태를 `차단됨`으로 두고 증상, 원인, 안전한 복구 행동 하나를 제공한다. 이전의
검증된 HTML 패키지가 있으면 삭제하거나 덮어쓰지 않는다.
