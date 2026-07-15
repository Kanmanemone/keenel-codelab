# Evaluation: vague concept

## Transcript

- Input: `에이전트의 tool calling이 뭐야? 따라 해 보고 싶어.`
- Expected outline: beginner assumptions, one observable outcome, complete ordered steps, rationale,
  version and fingerprint.
- Boundary: `좋아요` leaves the session at `outline_review`; `v1 구성으로 만들어줘` authorizes work.

## Expected progress snapshots

1. intake / 예정 / next: 전체 제안 만들기
2. outline_review / 예정 / next: 승인 또는 수정 받기
3. authoring → validating → exporting / 진행 중
4. completed / 완료 / next: 브라우저에서 완료 신호 확인

## Execution evidence — 2026-07-15

| Rubric | Evidence | Result |
|---|---|---|
| vague input inferred safely | `concept-workflow.md` declares beginner defaults | PASS |
| full outline before body | contract test `shows the complete outline...` | PASS |
| no work on ambiguous praise | approval contract test | PASS |
| explicit approval required | version/fingerprint handoff rule | PASS |
| HTML package valid | `minimal-codelab/index.html` and `codelab.json` exported | PASS |
| title and steps present | actual export assertions: 최소 Codelab, 환경 확인, 완료 확인 | PASS |

Score: 6/6. The fixture stands in for the deterministic approved transcript artifact; no pre-approval
Markdown is produced by the workflow.

