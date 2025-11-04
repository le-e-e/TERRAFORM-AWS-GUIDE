# ==============================================================================
# 보안 그룹 모듈 출력값 정의
# ==============================================================================

output "web_server_sg_id" {
  description = "웹 서버 보안 그룹 ID"
  value       = aws_security_group.web_server.id
}

output "database_sg_id" {
  description = "데이터베이스 보안 그룹 ID"
  value       = aws_security_group.database.id
}

output "lambda_sg_id" {
  description = "Lambda 함수 보안 그룹 ID"
  value       = aws_security_group.lambda.id
}

output "alb_sg_id" {
  description = "Application Load Balancer 보안 그룹 ID"
  value       = aws_security_group.alb.id
}

