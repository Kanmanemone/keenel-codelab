# Contract: Internal CLaaT Markdown

## Purpose

승인된 StepProposal을 CLaaT가 HTML Codelab으로 변환할 수 있는 단일 Markdown 원본으로
표현한다. 공식 예시는
[sample/codelab.md](https://github.com/googlecodelabs/tools/blob/main/sample/codelab.md)를
기준으로 한다.

## File and Encoding

- 경로: `.work/codelabs/{request-id}/codelab.md`
- 인코딩: UTF-8 without BOM
- 줄바꿈: LF
- 최대 크기: 1 MB
- 미해결 placeholder, 작성자 전용 절대 경로, 비밀 정보 금지

## Metadata Contract

모든 metadata는 첫 H1 제목보다 앞에 `key: value` 한 줄 형식으로 위치한다.

```markdown
author: Keenel Codelab Agent Harness
summary: 한 문장 학습 결과 요약
id: lowercase-hyphenated-id
categories: category-one,category-two
environments: Web
status: Published
feedback link: 공개된 피드백 URL 또는 프로젝트 저장소 URL
```

| Key | Required | Rules |
|-----|----------|-------|
| author | yes | 비어 있지 않음 |
| summary | yes | 한 줄, 학습 결과 중심 |
| id | yes | `^[a-z0-9]+(?:-[a-z0-9]+)*$` |
| categories | yes | 쉼표로 구분된 1개 이상 |
| environments | yes | MVP는 `Web` |
| status | yes | 전달 가능한 최종본은 `Published` |
| feedback link | conditional | 유효한 공개 URL이 있을 때 포함 |

## Title and Step Contract

- Codelab 제목은 정확히 하나의 H1(`#`)으로 작성한다.
- 각 Codelab 단계는 H2(`##`)이며 승인된 단계 이름과 순서를 그대로 사용한다.
- H2 바로 다음에는 `Duration: H:MM:SS`를 둔다.
- 각 단계 본문에는 목적, 수행 행동, 짧은 이유, 관찰 가능한 완료 신호와 다음 단계가 있어야
  한다.
- 마지막 완료 단계는 `Duration: 0:00:00`을 사용할 수 있다.
- 심화 내용은 `선택 사항`임을 표시하고 필수 단계 완료 신호를 가리지 않는다.

## Commands and Code

모든 실행 예시는 코드 블록 앞뒤에 다음을 명시한다.

1. 실행 위치 또는 대상 파일 경로
2. 필요한 입력이나 사전 상태
3. 복사 가능한 명령 또는 코드
4. 기대 출력 또는 눈으로 확인할 성공 신호
5. 대표 실패 증상과 가장 짧은 안전한 복구

셸 종류는 코드 펜스 언어로 표시하고, Agent에게 입력하는 명령은 `에이전트 입력창`으로
명확히 구분한다.

## Source References

URL 기반 Codelab은 마지막 단계 또는 참고 자료 영역에 실제 사용한 페이지의 제목과 URL을
표시한다. 접근하지 못한 URL을 근거로 인용하지 않고, 원문의 긴 문장을 복제하지 않는다.

## Pre-export Validation

다음을 모두 통과해야 `Export-Codelab.ps1`을 호출할 수 있다.

- metadata 필수 필드와 id 형식 유효
- H1 정확히 하나
- H2 단계 수와 이름이 승인된 StepProposal과 일치
- 모든 단계에 Duration과 완료 신호 존재
- 명령·코드의 위치와 기대 결과 존재
- 주요 실패 지점의 복구 경로 존재
- 미해결 placeholder와 비밀 정보 없음
- UTF-8/LF 및 1 MB 제한 준수
