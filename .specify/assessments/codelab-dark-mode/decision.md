# Decision: 생성된 Codelab의 선택 가능한 표시 모드

- **Slug**: codelab-dark-mode
- **Decided**: 2026-07-20T00:13:20+09:00
- **Verdict**: needs-clarification
- **Artifacts reviewed**: intake.md | research.md | problem.md | concept.md

## Scorecard

| Criterion | Rating | Justification |
|-----------|--------|---------------|
| Problem validity | adequate | 다크 표시를 원하는 사용자가 현재 Codelab 안에서 선호하는 읽기 환경을 선택할 수 없다는 직접 요청은 있으나, 영향받는 사용자 규모와 불편의 강도는 확인되지 않았다. |
| Evidence strength | weak | research의 전체 신뢰도가 `low`이며 stated demand 1건 외에 반복 요청, 관측 행동, 사용 데이터 또는 검증된 외부 선례가 없다. |
| Value vs. inaction | weak | 구현하지 않으면 요청자의 요구가 충족되지 않는다는 점은 분명하지만, 학습·사용 영향과 우회 수단의 한계가 정량화되지 않아 비용 대비 가치를 비교할 수 없다. |
| Feasibility / appetite | adequate | 수동 전환으로 한정한 Option A가 `small` appetite의 경계를 제시하지만, 고정된 CLaaT 출력에 안전하게 적용할 수 있는지 아직 검증되지 않아 잠정적이다. |
| Strategic fit | adequate | 학습자의 읽기 경험을 우선하고 최소 복잡성을 택한다는 constitution의 학습자 여정 및 가벼움 원칙과 부합하지만, 실제 학습자 영향 근거가 부족하다. |
| Risk posture | weak | CLaaT 출력 구조, 패키지 무결성, 색상 대비, 모바일 UI 위험은 식별됐지만 검증 또는 완화 근거가 없고 핵심 범위 가정도 승인되지 않았다. |

## Verdict & Rationale

`needs-clarification`으로 판정한다. 정의된 문제와 추천 개념 Option A는 명세 후보로서 충분히 구체적이고 프로젝트 원칙에도 대체로 맞지만, `go`의 필수 조건인 evidence strength `adequate`를 충족하지 못한다. 현재는 사용자 요청 1건만 확인됐고 실제 사용 상황과 영향, 고정된 CLaaT 출력에서의 적용 가능성, 최소 범위 가정의 수용 여부가 검증되지 않았다. 이 근거를 보강하지 않은 채 `/speckit-specify`로 넘기면 가치와 위험을 가정으로 대체하게 된다.

## If needs-clarification

- **Blocking questions**: [NEEDS CLARIFICATION: 이 요청이 해결하려는 대표 사용 환경과 구체적인 불편은 무엇이며, 반복 요청·사용 관찰·명시적인 제품 우선순위 중 어떤 추가 수요 근거가 있는가?]
- **Blocking questions**: [NEEDS CLARIFICATION: 고정된 CLaaT v2.2.6 생성 패키지에서 수동 표시 전환을 제공하면서 기존 HTML·패키지 무결성 검사를 유지할 수 있다는 검증 근거가 있는가?]
- **Blocking questions**: [NEEDS CLARIFICATION: Option A의 경계인 신규 Codelab만 적용, 밝은 초기 상태, 재방문 간 선택 미보존을 요청자가 수용하는가?]
- **Blocking questions**: [NEEDS CLARIFICATION: 첫 범위에서 지원할 브라우저·기기, 핵심 콘텐츠 요소, 색상 대비 및 키보드·스크린 리더 기준은 무엇인가?]
- **Revisit stage**: research
