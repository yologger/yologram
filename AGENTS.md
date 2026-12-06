# yologram 프로젝트 지침

## 프로젝트 구조

- 루트 레포(yologram)는 README(아키텍처)·docs/·AGENTS.md(+CLAUDE.md 포인터)만 관리. 각 프로젝트는 별도 레포 (2026-12 모노레포에서 분리, 커밋 이력은 git filter-repo로 보존). 로컬에서는 루트 아래에 각 레포를 clone해 두고 루트 .gitignore로 제외
- yologram-api/: Spring Boot MVC (Kotlin) — github.com/yologger/yologram-api
- yologram-web/: React — github.com/yologger/yologram-web
- yologram-worker/: Spring Boot 비동기 워커 (Kotlin) — 주기 작업(@Scheduled)·SQS 배치 소비 — github.com/yologger/yologram-worker
- yologram-admin-web/: 어드민 웹 (React, web과 동일 스택) — github.com/yologger/yologram-admin-web
- 프로젝트 코드 변경은 해당 프로젝트 레포에서 커밋·push한다 (루트는 프로젝트 코드를 추적하지 않음)

## 인프라

- IaC: Terraform — 별도 레포 yologger-terraform (yologram-infra → 2026-08 이 레포 terraform/로 이관 → 2026-12 다시 분리. 이전 커밋 이력은 이 레포에 남아 있다)
- ECS Fargate: api(5000), worker(FARGATE_SPOT, 인바운드 없음)
- API Gateway: api.yologram.link → /api/v1/{proxy+}는 api
- web: S3 + CloudFront (web.yologram.link)
- admin-web: S3 + CloudFront (admin.yologram.link)
- 검색: OpenSearch 셀프호스팅 (Lightsail, opensearch.yologram.link) — 게시글 인덱싱까지 구현(api가 SQS 발행, worker가 색인), 검색 API는 예정

## CI/CD

- GitHub Actions 사용 — 워크플로는 각 프로젝트 레포의 .github/workflows/에 있다 (루트 레포에는 없음)
- 각 레포 master push 시 배포 (.md만 변경 시 제외)
- ECR push 시 이미지 태그: {branch}-{commit SHA 8자리}
- 배포 결과 Discord 봇 알림 (레포별 Secrets: DISCORD_BOT_TOKEN, DISCORD_CHANNEL_ID)

## 커밋 메시지 컨벤션

- 형식: [프로젝트명] 타입: 설명
- 예시: [yologram-api] feat: actuator 의존성 추가
- 루트 레포 변경: [all] chore: 프로젝트 구조 변경

## 작업 규칙

- 에이전트 지침의 단일 소스는 AGENTS.md다(루트·각 프로젝트 모두). CLAUDE.md는 AGENTS.md를 가리키는 포인터일 뿐이라 내용을 두지 않는다 — 지침 추가·수정은 AGENTS.md만 고친다(두 파일 동일 유지 규칙은 중복 관리 비용 때문에 폐기)
- 코드 개발/수정 시 관련 문서(README.md, AGENTS.md, 루트 docs/)를 함께 최신화할 것
- 문서는 루트 docs/에 통합 관리: docs/todos.md(구현해야 할 기능) + docs/done.md(구현 완료된 기능 + 설계 근거) + docs/rules.md(구현 시 따라야 할 제약·참고사항). 모두 프로젝트 구분 없는 평면 구조 — todos.md는 우선순위 순 기능 목록(미러링 기능은 프로젝트별 하위 체크, 도메인 태그는 선택), done.md는 구현된 기능(대략 구현 순서) + 설계 근거(주제별), rules.md는 경로 규칙·호출 기준 등 구현 시 지켜야 할 제약·참고사항
- 브레인스토밍·플랜은 세션 대화로 진행하고, 결정된 "실제 할 일"만 docs/todos.md에 추가. 구현 완료 후 그 기능·설계 근거를 docs/done.md에 기록
- docs는 메인(루트) 에이전트만 갱신한다. 멀티에이전트 병렬 작업 시 서브에이전트는 docs read-only(참고만), 코드 변경 결과만 보고 — 단일 writer 유지로 충돌 방지
- 코드 변경 전 반드시 plan을 먼저 보여주고, 승인 후 적용
- commit은 사용자가 요청하거나 승인한 경우에만 수행
- 코드 구현 시 모든 케이스(정상/예외/엣지)에 대해 테스트코드 작성
- 코드 구현 시 신규라이브러리나 기술이 추가되면, 해당 프로젝트의 README.md에도 반영한다.
- 신규 API 추가 시 Swagger 문서화 필수
- 작업 전 루트 docs/ (todos.md=할 일, done.md=구현 기능·설계 근거, rules.md=제약·참고사항)를 참고할 것
- observability는 OpenTelemetry 기준으로 구성하고, 가능하면 기존 서비스와 동일하게 Grafana Cloud OTLP direct push 패턴을 우선 검토할 것
- 기능 구현·수정 후 curl로 API를 직접 호출해 검증한다. 이때 상태코드만 축약하지 말고 실제 응답 본문(JSON, 204는 상태 라인)을 항상 함께 보여준다. 데이터 변경 검증은 삭제/수정 전후 조회 결과까지 보여 실제 반영을 확인한다. 로컬 서버(api:5001) 실행·재기동은 사용자가 수행하므로, curl 전 서버가 떠 있는지 확인하고 안 떠 있으면 사용자에게 재기동을 요청한다. 조회(GET)는 자유 호출하되 데이터를 바꾸는 요청(작성/수정/삭제 POST·PATCH·DELETE)은 공유 RDS 변경이므로 사용자 승인 후 실행
