# yologram

모노레포 기반 프로젝트

- [https://web.v1.yologram.link/](https://web.v1.yologram.link/): React.js + Spring Boot MVC
- 테스트 계정: `tester0@yologram.link` / `tester0@`

## 아키텍처 디자인

```mermaid
flowchart LR
    Client([Client])

    Client -- "web.v1.yologram.link" --> CloudFront
    Client -- "admin.yologram.link" --> CloudFrontAdmin
    Client -- "api.yologram.link" --> APIGW

    subgraph AWS
        CloudFront --> S3["yologram-web-v1</br> (S3)"]
        CloudFrontAdmin --> S3Admin["yologram-admin-web</br> (S3)"]
        APIGW["API Gateway"]
        APIGW -- "/api/v1/*" --> ECS_API_V1["yologram-api-v1:5000</br> (ECS Fargate)"]

        ECS_API_V1 --> RDS[(RDS MySQL)]
        ECS_API_V1 --> VALKEY["ElastiCache</br> (Redis)"]

        ECS_API_V1 -- "publish" --> MQ[["SQS/Kinesis"]]

        ECS_WORKER["yologram-worker<br/> (ECS Fargate)"]
        MQ -. "consume" .-> ECS_WORKER

        OPENSEARCH[("OpenSearch</br> (Lightsail)")]
        ECS_WORKER -- "index" --> OPENSEARCH
        ECS_API_V1 -- "search" --> OPENSEARCH
    end
```

Overview
1. Aurora MySQL, Opensearch 
2. Worker에서 아래 작업 수행
    - SQS, Kinesis를 consume하여 비동기 처리
    - Opensearch indexing, full-indexing 처리
    - Cron Batch 작업 수행
    - 뉴스, RSS 구독 후 LLM 요약 → DB 저장 → Opensearch 단건 indexing
3. Elasticache(Valkey)에서 캐싱

## 프로젝트 & 기술 스택
- `yologram-api-v1`: Spring Boot MVC + Kotlin ([기술 스택](yologram-api-v1/README.md))
- `yologram-web-v1`: React + TypeScript ([기술 스택](yologram-web-v1/README.md))
- `yologram-worker`: Spring Boot + Kotlin ([기술 스택](yologram-worker/README.md))
    - SQS 비동기 처리
    - Kinesis stream 처리
    - Cron Batch 실행
- `yologram-admin-web`: React + TypeScript 기반 ([기술 스택](yologram-admin-web/README.md))
    - 어드민 웹

## CI/CD

- GitHub Actions (디렉토리별 독립 트리거)
- ECR push 시 이미지 태그: {branch}-{commit SHA 8자리}
- 배포 결과 Discord 웹훅 알림

## Todos

해야 할 작업은 [/docs/todos.md](/docs/todos.md) 참조

## Dones

완료 된 작업은 [/docs/done.md](/docs/done.md) 참조