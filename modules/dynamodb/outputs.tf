# ==============================================================================
# DynamoDB 모듈 출력값 정의
# ==============================================================================

output "table_id" {
  description = "DynamoDB 테이블 ID"
  value       = aws_dynamodb_table.main.id
}

output "table_arn" {
  description = "DynamoDB 테이블 ARN"
  value       = aws_dynamodb_table.main.arn
}

output "table_name" {
  description = "DynamoDB 테이블 이름"
  value       = aws_dynamodb_table.main.name
}

output "table_stream_arn" {
  description = "DynamoDB 테이블 스트림 ARN (스트림 활성화 시)"
  value       = aws_dynamodb_table.main.stream_arn
}

