output "knowledge_base_id" {
  description = "KB ID — Retrieve·RetrieveAndGenerate·start-ingestion-job 호출에 사용"
  value       = aws_bedrockagent_knowledge_base.yologger.id
}

output "data_source_id" {
  description = "데이터 소스 ID — start-ingestion-job 호출에 사용"
  value       = aws_bedrockagent_data_source.yologger.data_source_id
}

output "source_bucket" {
  description = "원본 문서를 올릴 버킷"
  value       = aws_s3_bucket.kb_source.bucket
}
