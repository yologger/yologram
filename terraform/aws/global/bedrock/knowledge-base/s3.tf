# KB 원본 문서 버킷 — 여기에 올린 파일이 sync(ingestion) 때 청킹·임베딩되어 S3 Vectors 인덱스에 들어간다.
# 문서를 올리는 것만으로는 반영되지 않는다. aws bedrock-agent start-ingestion-job 으로 sync 해야 검색된다.
resource "aws_s3_bucket" "kb_source" {
  bucket = "yologger-kb-source"
}

resource "aws_s3_bucket_public_access_block" "kb_source" {
  bucket = aws_s3_bucket.kb_source.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
