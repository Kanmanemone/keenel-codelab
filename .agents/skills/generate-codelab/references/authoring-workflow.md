# Approved outline authoring workflow

이 흐름은 최신 제안의 버전과 fingerprint에 대한 명시적 승인이 세션에 기록된 뒤에만 실행한다.

1. `.work/codelabs/{request-id}/session.json`에 요청 종류, 상태, 최신 제안, 승인 결정을 저장한다.
2. `templates/codelab-template.md`를 바탕으로 `.work/codelabs/{request-id}/codelab.md`를 UTF-8
   without BOM, LF로 작성한다. 승인된 단계 이름과 순서를 그대로 사용한다.
3. 각 단계에 목적, 실행 위치, 복사 가능한 행동, 짧은 이유, 관찰 가능한 완료 신호,
   대표 실패 증상과 안전한 복구, 다음 단계를 적는다.
4. metadata, 정확히 하나인 H1, H2/Duration, 1 MB 제한, placeholder·비밀·작성자 절대 경로
   부재를 pre-export validation으로 확인한다.
5. 다음처럼 문자열 조립 없이 wrapper를 호출한다.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\Export-Codelab.ps1 `
  -Source .\.work\codelabs\{request-id}\codelab.md `
  -RequestId {request-id} -PassThru
```

6. 반환된 `index.html`, 같은 폴더의 `codelab.json`, 제목, 승인된 단계 이름, 로컬 자산을
   검사한다. 실패하면 `차단됨`과 증상·원인·복구 한 가지를 알리고 기존 성공 패키지를 보존한다.
7. 성공하면 상태를 `completed`로 바꾸고 최종 경로와 브라우저에서 볼 완료 신호를 알린다.

승인된 구성을 유지할 수 없어 실질적인 단계 변경이 필요하면 작성하지 말고
`outline_review`로 돌아가 새 전체 제안과 재승인을 받는다.

