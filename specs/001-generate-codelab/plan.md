# Implementation Plan: Codelab 생성 Agent Harness

**Branch**: `001-generate-codelab` | **Date**: 2026-07-15 | **Spec**: [spec.md](./spec.md)

**Input**: 사용자의 개념 또는 URL을 바탕으로 승인된 단계 구성의 Markdown 원본을 만든 뒤,
프로젝트가 자동 준비한 `claat.exe`로 HTML Codelab을 생성해 반환한다.

## Summary

Agent Harness는 대화 상태를 `요청 접수 → 단계 검토 → 승인 → Markdown 작성 → HTML 변환 →
완료`로 관리한다. 명시적 승인 전에는 Codelab 본문을 작성하지 않는다. 승인 후에는
CLaaT 형식의 Markdown을 작업 디렉터리에 단일 원본으로 저장하고, 프로젝트 내부
PowerShell 래퍼를 통해 `claat export -f html`을 실행한다. 고정된 `v2.2.6` Windows x64
실행 파일이 도구 캐시에 없거나 무결성 검증에 실패하면 공식 릴리스에서 원자적으로 다시
다운로드한다. 최종 산출물은 HTML 패키지와 그 진입점인 `index.html`이며, 사용자는
CLaaT를 별도로 설치하거나 PATH를 수정하지 않는다.

## Progress Overview

<!-- tasks.md 생성 후에는 tasks.md가 작업 단위 상태의 기준이다. -->

**Current Phase**: Phase 2 작업 생성 완료

**Current Outcome**: `tasks.md`에 37개 구현·검증 작업과 스토리별 Checkpoint 확정

**Next Action**: `/speckit-implement`로 T001부터 구현 시작

**Blockers**: 없음

| Phase | Outcome | Entry Condition | Done Condition | Status |
|-------|---------|-----------------|----------------|--------|
| 0. 조사 | CLaaT 버전·자산·무결성 기준 확정 | 승인된 spec.md 존재 | 모든 기술 미결정 사항 해소 | 완료 |
| 1. 설계 | 데이터 모델·계약·검증 경로 확정 | research.md 완료 | 설계 산출물 상호 일치 | 완료 |
| 2. 작업 생성 | 실행 가능한 tasks.md 생성 | 설계 게이트 통과 | 모든 요구사항이 작업에 매핑 | 완료 |
| 3. 구현 | Agent 워크플로와 변환 도구 구현 | tasks.md 승인 | 단위·통합 테스트 통과 | 예정 |
| 4. 검증 | 초보자 Quick Start와 실제 HTML 검증 | 구현 완료 | 헌법 품질 게이트 증거 확보 | 예정 |

## Technical Context

**Language/Version**: Agent 지침과 Codelab 원본은 Markdown; 자동화는 Windows PowerShell
5.1 호환 문법으로 작성하고 PowerShell 7에서도 검증

**Primary Dependencies**: Google Codelabs CLaaT 릴리스 `v2.2.6`의
`claat-windows-amd64.exe`; PowerShell 기본 제공 `Invoke-WebRequest`, `Get-FileHash`,
프로세스 실행 기능; CLaaT 내장 HTML 렌더러

**Storage**: 파일 시스템. 추적 파일은 `config/claat.lock.json`, Agent skill, 스크립트,
템플릿이며 런타임 파일은 `.tools/claat/`, `.work/codelabs/`, `dist/codelabs/`에 분리

**Testing**: Pester 5 계열 단위 테스트, 고정 Markdown fixture 기반 통합 테스트, 실제
`claat.exe` 변환 smoke test, HTML 진입점·단계 제목·메타데이터 검사

**Target Platform**: Windows 10/11 x64, Windows PowerShell 5.1 이상; 최초 도구 준비 시
HTTPS로 GitHub Releases에 접근 가능해야 하며 검증된 캐시가 있으면 이후 오프라인 변환 가능

**Project Type**: Codex Agent skill과 로컬 PowerShell 도구 체인을 결합한 단일 프로젝트

**Performance Goals**: 10 Mbps 이상의 연결에서 최초 9.7 MB 도구 준비 60초 이내; 캐시된
도구로 1 MB 이하·30단계 이하 Markdown을 10초 이내 HTML로 변환; 상태 변화는 한 응답
안에서 표시

**Constraints**: 명시적 승인 전 본문 생성 금지; 전역 설치·PATH 변경 금지; 다운로드는
고정 HTTPS URL만 허용; 크기와 SHA-256 검증 필수; 부분 다운로드와 실패한 출력은 최종
경로에 노출 금지; CLaaT 저장소가 보관 상태이므로 버전 자동 승격 금지

**Scale/Scope**: 한 세션에서 한 Codelab 생성; 주 경로 최대 30단계·Markdown 1 MB;
Windows x64 MVP만 지원; 최종 HTML 패키지의 기본 진입점은 `index.html`

## Constitution Check

*GATE: Phase 0 전 통과했으며 Phase 1 설계 후 재검증함.*

| Gate | 설계 증거 | 결과 |
|------|-----------|------|
| 학습자 여정 | 단계 제안과 승인 후에만 본문을 만들고, 최종 HTML까지 하나의 필수 경로로 연결 | PASS |
| 진행 가시성 | 세션 상태와 현재·다음 행동·차단 이유를 ProgressSnapshot으로 일관되게 표시 | PASS |
| 한 단계, 한 목적 | StepDefinition이 목적·행동·확인 신호를 각각 하나씩 요구 | PASS |
| 실행 가능성 | Quick Start가 도구 준비, 변환, 캐시 재사용, HTML 확인을 기대 결과와 함께 검증 | PASS |
| 초보자 문서 | 루트 README에 목적, 준비, 빠른 시작, 구조, 검증, 오류 복구, 진행 상태를 포함하도록 계획 | PASS |
| 가벼움과 복구 | PowerShell 기본 기능과 단일 CLaaT 바이너리만 사용하고 다운로드·변환 실패별 복구 계약 제공 | PASS |

**Post-design result**: 모든 게이트를 통과했다. 예외 승인이나 헌법 위반은 없다.

## Project Structure

### Documentation (this feature)

```text
specs/001-generate-codelab/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   ├── agent-workflow.md
│   ├── codelab-markdown.md
│   └── claat-toolchain.md
└── tasks.md
```

### Source Code (repository root)

```text
.agents/
└── skills/
    └── generate-codelab/
        └── SKILL.md

config/
└── claat.lock.json

templates/
└── codelab-template.md

scripts/
├── Ensure-Claat.ps1
└── Export-Codelab.ps1

tests/
├── fixtures/
│   └── minimal-codelab.md
├── unit/
│   └── Ensure-Claat.Tests.ps1
└── integration/
    └── Export-Codelab.Tests.ps1

.tools/
└── claat/v2.2.6/windows-amd64/claat.exe   # 런타임 캐시, Git 제외

.work/
└── codelabs/{request-id}/                 # session.json, 내부 codelab.md, 임시 출력

dist/
└── codelabs/{request-id}/{codelab-id}/    # index.html과 CLaaT 생성 자산

README.md
```

**Structure Decision**: 대화 제어는 프로젝트 Agent skill 한 곳에 두고, 다운로드와 변환처럼
결정적이어야 하는 작업만 두 개의 PowerShell 스크립트로 격리한다. Markdown 템플릿과
CLaaT 잠금 파일을 추적하고 실행 파일·세션 원본·생성 HTML은 런타임 디렉터리로 분리해
저장소를 가볍게 유지한다.

## Complexity Tracking

헌법 위반이나 정당화가 필요한 추가 복잡성은 없다. CLaaT 바이너리는 사용자의 명시적
요구이며, 전역 설치 대신 검증된 프로젝트 캐시로 제한해 영향을 최소화한다.
