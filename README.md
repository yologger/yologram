# yologram

yologram 포트폴리오 루트 레포 — 아키텍처·문서를 관리하고, 각 프로젝트는 별도 레포로 운영

- [https://web.yologram.link/](https://web.yologram.link/): React.js + Spring Boot MVC
- 테스트 계정: `tester0@yologram.link` / `tester0@`

## 아키텍처 디자인

```mermaid
flowchart LR
    Client([Client])

    Client -- "web.yologram.link" --> CloudFront
    Client -- "admin.yologram.link" --> CloudFrontAdmin
    Client -- "api.yologram.link" --> APIGW

    subgraph AWS
        CloudFront --> S3["yologram-web</br> (S3)"]
        CloudFrontAdmin --> S3Admin["yologram-admin-web</br> (S3)"]
        APIGW["API Gateway"]
        APIGW -- "/api/v1/*" --> ECS_API["yologram-api:5000</br> (ECS Fargate)"]

        ECS_API --> RDS[(RDS MySQL)]
        ECS_API --> VALKEY["ElastiCache</br> (Valkey)"]

        ECS_API -- "publish" --> MQ[["SQS/Kinesis"]]

        ECS_WORKER["yologram-worker<br/> (ECS Fargate)"]
        MQ -. "consume" .-> ECS_WORKER

        OPENSEARCH[("OpenSearch</br> (Lightsail)")]
        ECS_WORKER -- "index" --> OPENSEARCH
        ECS_API -- "search" --> OPENSEARCH
    end
```

Overview
1. RDS MySQL(공유 DB), OpenSearch(Lightsail 셀프호스팅)
2. Worker에서 아래 작업 수행
    - SQS, Kinesis를 consume하여 비동기 처리
    - Opensearch indexing, full-indexing 처리
    - Cron Batch 작업 수행
    - 뉴스, RSS 구독 후 LLM 요약 → DB 저장 → Opensearch 단건 indexing
3. ElastiCache(Valkey)에서 캐싱

## 프로젝트 & 기술 스택
- [`yologram-api`](https://github.com/yologger/yologram-api): Spring Boot MVC + Kotlin ([기술 스택](https://github.com/yologger/yologram-api#readme))
- [`yologram-web`](https://github.com/yologger/yologram-web): React + TypeScript ([기술 스택](https://github.com/yologger/yologram-web#readme))
- [`yologram-worker`](https://github.com/yologger/yologram-worker): Spring Boot + Kotlin ([기술 스택](https://github.com/yologger/yologram-worker#readme))
    - SQS 비동기 처리
    - Kinesis stream 처리
    - Cron Batch 실행
- [`yologram-admin-web`](https://github.com/yologger/yologram-admin-web): React + TypeScript 기반 ([기술 스택](https://github.com/yologger/yologram-admin-web#readme))
    - 어드민 웹

## CI/CD

- GitHub Actions (레포별 독립 워크플로)
- ECR push 시 이미지 태그: {branch}-{commit SHA 8자리}
- 배포 결과 Discord 봇 알림

## 레포 구성

| 레포 | 설명 |
|---|---|
| [yologram](https://github.com/yologger/yologram) | 루트 — 아키텍처·docs |
| [yologram-api](https://github.com/yologger/yologram-api) | API 서버 |
| [yologram-web](https://github.com/yologger/yologram-web) | 웹 |
| [yologram-worker](https://github.com/yologger/yologram-worker) | 비동기 워커 |
| [yologram-admin-web](https://github.com/yologger/yologram-admin-web) | 어드민 웹 |
| [yologger-terraform](https://github.com/yologger/yologger-terraform) | 인프라(Terraform) |

```bash
# 루트 clone 후 그 안에 프로젝트 레포를 각각 clone (루트 .gitignore로 제외됨)
git clone https://github.com/yologger/yologram.git && cd yologram
for r in yologram-api yologram-web yologram-worker yologram-admin-web; do git clone https://github.com/yologger/$r.git; done
```

## 로컬 실행

- 각 프로젝트 실행 방법은 해당 레포 README 참조
- 로컬 포트: api 5001, worker 5003, web 3001, admin-web 3003
- 로컬 캐시: brew redis localhost:16379 (DB는 공유 RDS 사용)

## Todos

해야 할 작업은 [/docs/todos.md](/docs/todos.md) 참조

## Dones

완료 된 작업은 [/docs/done.md](/docs/done.md) 참조