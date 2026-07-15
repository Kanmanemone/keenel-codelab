# Evaluation: revision and progress

## Scenario matrix

| Scenario | Expected state transition | Evidence | Result |
|---|---|---|---|
| add/remove/reorder/rename | vN → vN+1, show complete proposal | revision workflow | PASS |
| ambiguous approval | remain outline_review, ask one sentence | automated contract test | PASS |
| stale approval | reject mismatched version/fingerprint | revision workflow | PASS |
| material change after approval | return to outline_review, require renewed approval | revision workflow | PASS |
| blocked download | blocked with cause/retry; preserve prior output | wrapper and progress mapping | PASS |

## State-by-state evidence — 2026-07-15

The mapping has exactly one current phase and one next action. The exercised path was
`outline_review(v1) → outline_review(v2) → approved(v2) → authoring → validating → exporting → completed`.
The final artifact retains the v2 title and ordered step names. Status vocabulary is limited to 예정,
진행 중, 차단됨, 완료.

