author: Keenel Codelab Agent Harness
summary: 최소 Codelab을 HTML로 변환하고 결과를 확인한다
id: minimal-codelab
categories: codelab,validation
environments: Web
status: Published

# 최소 Codelab

## 환경 확인
Duration: 0:01:00

**목적**: 변환할 Markdown 원본의 구조를 확인한다.

**실행 위치 또는 대상**: 저장소 루트의 `tests/fixtures/minimal-codelab.md`

제목과 두 단계가 보이는지 확인한다. 이 확인은 CLaaT가 읽을 입력이 준비됐다는 뜻이다.

**완료 확인**: `환경 확인`과 `완료 확인` 단계가 순서대로 보인다.

**문제가 생기면**: 파일이 없으면 저장소 루트에서 다시 시작한다.

**다음 단계**: HTML로 변환한다.

## 완료 확인
Duration: 0:00:00

**목적**: 생성된 HTML의 핵심 내용을 확인한다.

**실행 위치 또는 대상**: 생성된 `minimal-codelab/index.html`

브라우저 또는 텍스트 검색으로 제목과 두 단계 이름을 확인한다.

**완료 확인**: HTML에 `최소 Codelab`, `환경 확인`, `완료 확인`이 모두 존재한다.

**문제가 생기면**: 변환 진단에서 누락된 metadata 또는 단계 이름을 확인한다.

**다음 단계**: 원하는 개념으로 새 Codelab을 만든다.
