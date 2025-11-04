# ==============================================================================
# RDS 모듈 출력값 정의
# ==============================================================================

output "db_instance_id" {
  description = "RDS 인스턴스 ID"
  value       = aws_db_instance.main.id
}

output "db_instance_arn" {
  description = "RDS 인스턴스 ARN"
  value       = aws_db_instance.main.arn
}

output "db_endpoint" {
  description = "RDS 인스턴스 엔드포인트 (연결 주소)"
  value       = aws_db_instance.main.endpoint
}

output "db_address" {
  description = "RDS 인스턴스 주소 (호스트명)"
  value       = aws_db_instance.main.address
}

output "db_port" {
  description = "RDS 인스턴스 포트"
  value       = aws_db_instance.main.port
}

output "db_name" {
  description = "데이터베이스 이름"
  value       = aws_db_instance.main.db_name
}

output "db_username" {
  description = "데이터베이스 마스터 사용자 이름"
  value       = aws_db_instance.main.username
  sensitive   = true
}

