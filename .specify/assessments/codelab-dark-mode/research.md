# Idea Research: 생성된 Codelab의 다크 모드 지원

- **Slug**: codelab-dark-mode
- **Created**: 2026-07-19T23:45:35+09:00
- **Evidence confidence (overall)**: low

## Users & Demand

- 프로젝트 사용자가 생성된 Codelab에 다크 모드와 클릭 가능한 모드 전환 토글을 명시적으로 요청했다. 이는 직접적인 stated demand 1건이지만, 반복 요청이나 실제 이용 행동을 보여 주는 근거는 아니다. — [source: `.specify/assessments/codelab-dark-mode/intake.md:10`] (confidence: medium, cited)
- 요청의 구체적 계기와 사용자 피드백은 아직 기록되지 않아 문제 빈도나 불편의 강도를 판단할 수 없다. — [source: `.specify/assessments/codelab-dark-mode/intake.md:18-19`] (confidence: high, cited)
- 지원 티켓 수, Codelab 조회 환경, 다크 모드 사용 비율, 체류 시간 같은 관측 데이터는 현재 평가 자료에 제공되지 않았다. — [ASSUMPTION: 현재 저장소와 intake에 제공된 자료만 기준] (confidence: low)

## Prior Art

- 저장소의 Markdown, PowerShell, HTML, CSS, JavaScript, JSON, YAML과 Git 이력에서 `dark mode`, `prefers-color-scheme`, `color-scheme`, `theme toggle`, `localStorage`를 검색했으나 기존 테마 구현이나 과거 시도를 찾지 못했다. 검색 범위 밖의 논의까지 없었다는 뜻은 아니다. — [source: repository-wide `rg` and `git log -S` search on 2026-07-19] (confidence: medium, cited)
- 현재 내부 선례는 CLaaT가 HTML 패키지를 생성하고 래퍼가 `index.html`, `codelab.json`, 제목, 단계, 로컬 자산 존재 여부를 검증한 뒤 패키지를 게시하는 흐름이다. — [source: `scripts/Export-Codelab.ps1:107-130,146-180`] (confidence: high, cited)
- 기존 품질 감사는 생성 HTML을 직접 편집하지 않고 전체 형제 패키지를 전달 단위로 삼았다고 기록한다. — [source: `tests/evals/artifact-quality.md:16-18`] (confidence: high, cited)
- 외부 제품이나 오픈소스의 다크 모드 선례는 조사하지 못했다. 현재 웹 도구가 이 평가 스킬이 요구하는 연결 대상 IP 검증을 제공하지 않아 외부 페이지 가져오기를 거부했다. — [source: research execution constraint] (confidence: high, cited)

## Market & Context

- 현재 확인된 대안은 CLaaT가 생성하는 기본 표시 방식을 그대로 사용하는 것이다. 저장소에서 별도의 테마 전환 기능은 발견되지 않았다. — [source: repository-wide theme-term search on 2026-07-19; `tests/evals/artifact-quality.md:17-18`] (confidence: medium, cited)
- 사용자는 브라우저나 운영체제 차원의 색상 조정 기능으로 불편을 완화할 수 있을 가능성이 있다. — [ASSUMPTION: 실제 대상 사용자의 설정 및 이용 행태 자료 없음] (confidence: low)
- 아무것도 하지 않을 경우 현재 제기된 사용자의 다크 모드 요구는 충족되지 않는다. 그 영향의 크기나 추가 사용자 수는 알 수 없다. — [source: `.specify/assessments/codelab-dark-mode/intake.md:10,19`] (confidence: medium, cited)

## Data & Constraints

- 생성 도구는 Windows AMD64용 CLaaT `v2.2.6` 릴리스에 고정되어 있고, 잠금 파일에는 보고 버전과 크기 및 SHA-256이 기록돼 있다. — [source: `config/claat.lock.json:2-9`] (confidence: high, cited)
- 기본 출력 위치는 `dist/codelabs`이며, 생성은 임시 staging에서 수행된 후 검증된 전체 디렉터리가 목적지로 이동된다. — [source: `scripts/Export-Codelab.ps1:146-151,159-198`] (confidence: high, cited)
- 현재 검증기는 패키지 구조, 미해결 placeholder, 승인된 제목과 단계, 상대 로컬 자산의 존재를 검사하지만 테마 전환 동작이나 시각적 대비를 검사하는 항목은 확인되지 않는다. — [source: `scripts/Export-Codelab.ps1:107-130`; `tests/integration/Export-Codelab.Tests.ps1:59-79`] (confidence: high, cited)
- 다크 모드 적용 범위, 초기 모드, 사용자 선택 유지, 토글 위치, 모바일 동작, 접근성 기준은 아직 미정이다. — [source: `.specify/assessments/codelab-dark-mode/intake.md:23-28`] (confidence: high, cited)
- 기존 생성물의 수와 재생성 비용을 판단할 추적된 런타임 산출물은 저장소에 없다. 2026-07-15 감사에서도 `.tools`, `.work`, `.tmp`, `dist` 추적 파일이 없다고 기록했다. — [source: `tests/evals/artifact-quality.md:14`] (confidence: medium, cited)

## Evidence Against the Idea

- 현재 수요 근거가 명시적 요청 1건뿐이고 반복 수요나 관측 데이터가 없어, 전체 사용자에게 필요한 기능인지 판단하기 어렵다. — [source: `.specify/assessments/codelab-dark-mode/intake.md:10,18-19`; ASSUMPTION: 별도 사용자 조사 자료 없음] (confidence: medium)
- 기존 전달 원칙은 생성 HTML을 직접 편집하지 않는 것이므로, 다크 모드 추가가 이 원칙과 충돌하거나 유지보수 범위를 넓힐 수 있다. 실제 충돌 여부는 구현 방식을 정하기 전에는 알 수 없다. — [source: `tests/evals/artifact-quality.md:17-18`; ASSUMPTION: 변경 방식 미정] (confidence: medium)
- 기능의 핵심 동작과 접근성 기준이 미정이어서, 현재 상태에서는 완료 여부를 객관적으로 판정할 수 없다. — [source: `.specify/assessments/codelab-dark-mode/intake.md:23-28`] (confidence: high, cited)

## Gaps & Open Questions

- [NEEDS CLARIFICATION: 다크 모드가 필요한 대표 사용자와 실제 사용 환경은 무엇인가?]
- [NEEDS CLARIFICATION: 유사 요청, 불편 신고, 인터뷰 또는 사용 데이터가 추가로 있는가?]
- [NEEDS CLARIFICATION: 앞으로 생성하는 Codelab만 대상으로 하는가, 기존 산출물도 대상으로 하는가?]
- [NEEDS CLARIFICATION: 기본 모드는 고정값인가, 시스템 색상 설정을 따르는가?]
- [NEEDS CLARIFICATION: 사용자의 선택을 새로고침이나 재방문 이후에도 유지해야 하는가?]
- [NEEDS CLARIFICATION: 토글 위치와 모바일·키보드·스크린 리더 동작의 수용 기준은 무엇인가?]
- [NEEDS CLARIFICATION: 본문, 탐색, 코드 블록, 링크, 이미지 등 테마 적용 범위와 색상 대비 기준은 무엇인가?]
- [NEEDS CLARIFICATION: 외부 선례 조사를 수행할 수 있는 승인된 연결 검증 수단이나 사용자가 제공할 자료가 있는가?]

## Sources

- `.specify/assessments/codelab-dark-mode/intake.md` (repository artifact)
- `scripts/Export-Codelab.ps1` (repository source)
- `tests/integration/Export-Codelab.Tests.ps1` (repository test)
- `tests/evals/artifact-quality.md` (repository audit)
- `config/claat.lock.json` (repository configuration)
- `https://github.com/googlecodelabs/tools/releases/download/v2.2.6/claat-windows-amd64.exe` (host: `github.com`, policy: auto-refused — connected peer validation unavailable; URL observed in `config/claat.lock.json`, not fetched)
