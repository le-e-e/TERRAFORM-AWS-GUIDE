# ==============================================================================
# CloudWatch 모듈 출력값 정의
# ==============================================================================

output "log_group_name" {
  description = "CloudWatch Logs 그룹 이름"
  value       = aws_cloudwatch_log_group.main.name
}

output "log_group_arn" {
  description = "CloudWatch Logs 그룹 ARN"
  value       = aws_cloudwatch_log_group.main.arn
}

