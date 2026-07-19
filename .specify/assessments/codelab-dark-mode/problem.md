# Problem Definition: 생성된 Codelab의 표시 환경 적응성

- **Slug**: codelab-dark-mode
- **Created**: 2026-07-19T23:48:52+09:00
- **Inputs used**: intake.md | research.md

## Problem Statement

생성된 Codelab을 보는 사용자는 현재 Codelab 안에서 자신의 어두운 이용 환경이나 표시 선호에 맞는 읽기 경험을 선택할 수 없다. 이로 인해 적어도 요청을 제기한 사용자의 표시 선호가 충족되지 않지만, 영향받는 사용자 범위와 불편의 강도는 아직 확인되지 않았다.

## Affected Users & Stakeholders

- **Users**: 다크 표시 환경을 원하는 현재 프로젝트 사용자 — 생성된 Codelab의 기본 표시 방식만 사용해야 하며 선호하는 읽기 환경을 Codelab 안에서 선택할 수 없다.
- **Users**: [NEEDS CLARIFICATION: 같은 문제를 겪는 학습자의 규모, 기기, 브라우저, 주변 조명 조건은 무엇인가?]
- **Stakeholders**: [NEEDS CLARIFICATION: Codelab 산출물의 사용성과 접근성 기준을 결정하고 승인하는 역할은 누구인가?]
- **Stakeholders**: 프로젝트 유지관리자 — 생성 패키지의 기존 무결성과 검증 기준이 계속 충족되는지에 영향을 받는다.

## Goals

- 사용자가 생성된 Codelab을 자신의 표시 선호와 이용 환경에 맞춰 읽을 수 있게 한다.
- 지원되는 표시 조건 전반에서 본문, 탐색, 코드 등 학습에 필요한 정보의 가독성과 구분 가능성을 유지한다.
- 표시 환경이 달라져도 기존 Codelab의 단계 진행과 콘텐츠 이용이 방해받지 않도록 한다.
- 성공 여부를 반복 가능하게 확인할 수 있는 동작 및 접근성 기준을 확립한다.

## Non-Goals

- Codelab의 학습 내용, 단계 구성 또는 교육적 품질을 전면 재설계하는 일.
- 생성된 Codelab 이외의 프로젝트 문서나 개발 도구 전체에 공통 테마를 제공하는 일.
- 다크 표시 환경과 직접 관련 없는 Codelab 시각 디자인을 전면 개편하는 일.
- 확인되지 않은 모든 브라우저·기기 조합을 무제한으로 지원하는 일.

## Success Metrics

- [NEEDS CLARIFICATION: 대표 사용자 중 선호하는 표시 환경으로 Codelab을 이용할 수 있다고 확인한 비율과 목표값] (baseline: 직접 요청 1건 외 사용자 검증 없음)
- 정의된 모든 지원 표시 조건에서 핵심 콘텐츠와 단계 탐색을 완료할 수 있는 검증 시나리오의 통과율 (baseline: 표시 조건별 검증 시나리오 0개; target: 100%)
- 정의된 접근성 기준에 대한 자동 또는 수동 검사 통과율 (baseline: 다크 표시 환경 관련 검사 0개; target: 100%)
- 기존 패키지 구조·제목·단계·로컬 자산 무결성 검사 통과율 (baseline: 기존 공식 fixture 검사 통과; target: 100% 유지)
- [NEEDS CLARIFICATION: 사용자 보고 가독성 또는 시각적 편안함을 측정할 방법과 목표값] (baseline: unknown)

## Cost of Inaction

현재 상태가 유지되면 요청을 제기한 사용자는 생성된 Codelab 안에서 선호하는 어두운 표시 환경을 선택할 수 없고, 브라우저나 운영체제 수준의 우회 수단에 의존할 가능성이 있다. 추가 사용자에게 미치는 영향과 사업·학습 비용은 사용 데이터가 없어 정량화할 수 없다.

## Open Questions

- [NEEDS CLARIFICATION: 다크 표시 환경이 필요한 대표 사용자와 실제 사용 조건은 무엇인가?]
- [NEEDS CLARIFICATION: 유사 요청, 불편 신고, 인터뷰 또는 사용 데이터가 추가로 있는가?]
- [NEEDS CLARIFICATION: 앞으로 생성하는 Codelab만 대상으로 하는가, 기존 산출물도 대상으로 하는가?]
- [NEEDS CLARIFICATION: 처음 표시되는 환경은 고정값인가, 사용자의 시스템 색상 선호를 따르는가?]
- [NEEDS CLARIFICATION: 사용자의 표시 선택을 새로고침이나 재방문 이후에도 유지해야 하는가?]
- [NEEDS CLARIFICATION: 지원할 기기·브라우저 범위와 모바일 동작 기준은 무엇인가?]
- [NEEDS CLARIFICATION: 본문, 탐색, 코드 블록, 링크, 이미지 등 적용 범위와 색상 대비 기준은 무엇인가?]
- [NEEDS CLARIFICATION: 키보드 조작과 스크린 리더를 포함한 접근성 수용 기준은 무엇인가?]
