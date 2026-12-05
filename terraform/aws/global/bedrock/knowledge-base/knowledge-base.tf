resource "aws_bedrockagent_knowledge_base" "yologger" {
  name     = "yologger-kb"
  role_arn = aws_iam_role.kb.arn

  knowledge_base_configuration {
    type = "VECTOR"

    vector_knowledge_base_configuration {
      # amazon.titan-embed-text-v2:0 — 서울 리전 KB가 지원하는 유일한 텍스트 임베딩 모델
      # (cohere.embed-v4:0은 KB 미지원으로 생성 실패, Cohere v3는 서울 미지원). 한국어는 preview
      embedding_model_arn = local.embedding_model_arn

      embedding_model_configuration {
        bedrock_embedding_model_configuration {
          dimensions          = aws_s3vectors_index.kb.dimension
          embedding_data_type = "FLOAT32"
        }
      }
    }
  }

  storage_configuration {
    type = "S3_VECTORS"

    s3_vectors_configuration {
      index_arn = aws_s3vectors_index.kb.index_arn
    }
  }

  # role 정책이 붙기 전에 KB를 만들면 생성 시 권한 검증에서 실패할 수 있다
  depends_on = [aws_iam_role_policy.kb]
}

# 청킹은 기본값(약 300토큰, 20% 겹침) — vector_ingestion_configuration을 두지 않으면 기본 청킹이 적용된다
resource "aws_bedrockagent_data_source" "yologger" {
  name              = "yologger-kb-source"
  knowledge_base_id = aws_bedrockagent_knowledge_base.yologger.id

  data_source_configuration {
    type = "S3"

    s3_configuration {
      bucket_arn = aws_s3_bucket.kb_source.arn
    }
  }
}
