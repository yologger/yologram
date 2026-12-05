# KB 벡터 저장소 — S3 Vectors. OpenSearch Serverless와 달리 유휴 비용(OCU)이 없고
# 저장·넣기·검색 사용량만 과금된다.
resource "aws_s3vectors_vector_bucket" "kb" {
  vector_bucket_name = "yologger-kb-vector-bucket"
}

resource "aws_s3vectors_index" "kb" {
  vector_bucket_name = aws_s3vectors_vector_bucket.kb.vector_bucket_name
  index_name         = "yologger-kb-index"

  data_type       = "float32"
  dimension       = 1024 # 임베딩 모델(amazon.titan-embed-text-v2:0) 출력 차원과 반드시 같아야 한다
  distance_metric = "cosine"

  # Bedrock이 넣는 원문 청크(AMAZON_BEDROCK_TEXT)와 메타데이터(AMAZON_BEDROCK_METADATA)는 크기가 커서
  # filterable 메타데이터 한도(2KB)를 넘는다 — non-filterable로 지정하지 않으면 sync가 실패한다
  metadata_configuration {
    non_filterable_metadata_keys = ["AMAZON_BEDROCK_TEXT", "AMAZON_BEDROCK_METADATA"]
  }
}
