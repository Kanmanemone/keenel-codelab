# Revision and progress workflow

단계 추가·삭제·순서 변경·이름 변경, 대상 또는 학습 결과 변경은 material change다.
수정 시 이전 제안을 덮어쓰지 않고 버전을 1 증가시켜 전체 제안을 다시 표시한다. 정규화된
제안 JSON의 SHA-256 fingerprint를 새로 계산한다. 과거 버전이나 다른 fingerprint에 대한
승인은 stale approval이며 제작 권한이 아니다. 승인 뒤 material change가 생겨도 동일하게
`outline_review`로 돌아가 재승인을 받는다.

모호한 `좋아요`, 질문, 칭찬은 승인으로 간주하지 않고 “최신 vN 구성으로 제작을 시작해도
될까요?”라고 한 문장으로 확인한다.

## Single-source ProgressSnapshot

세션에 ProgressSnapshot 하나만 저장하고 모든 응답을 여기서 렌더링한다. 정확히 한 phase만
current다.

| workflow state | 전체 상태 | current phase | next action | recovery |
|---|---|---|---|---|
| intake, outline_review, approved | 예정 | 해당 상태 | 입력·수정·승인 중 하나 | 없음 |
| authoring, validating, exporting | 진행 중 | 해당 상태 | 바로 다음 처리 하나 | 없음 |
| blocked | 차단됨 | 실패한 상태 | 안전한 재시도 하나 | 증상과 원인 |
| completed | 완료 | completed | 브라우저에서 확인 | 없음 |

차단에서 복구할 때 기존 성공 결과와 승인 기록을 보존한다. 복구가 단계 구조를 바꾸면 새
제안과 재승인이 필요하고, 단순 다운로드 재시도처럼 구조를 바꾸지 않으면 직전 상태를 잇는다.

