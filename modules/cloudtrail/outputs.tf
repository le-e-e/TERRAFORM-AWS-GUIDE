# ==============================================================================
# CloudTrail 모듈 출력값 정의
# ==============================================================================

output "trail_id" {
  description = "CloudTrail 트레일 ID"
  value       = aws_cloudtrail.main.id
}

output "trail_arn" {
  description = "CloudTrail 트레일 ARN"
  value       = aws_cloudtrail.main.arn
}

output "trail_home_region" {
  description = "CloudTrail 홈 리전"
  value       = aws_cloudtrail.main.home_region
}

