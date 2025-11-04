# ==============================================================================
# IAM 모듈 출력값 정의
# ==============================================================================

output "role_id" {
  description = "IAM 역할 ID"
  value       = aws_iam_role.main.id
}

output "role_arn" {
  description = "IAM 역할 ARN"
  value       = aws_iam_role.main.arn
}

output "role_name" {
  description = "IAM 역할 이름"
  value       = aws_iam_role.main.name
}

# output "instance_profile_arn" {
#   description = "IAM 인스턴스 프로파일 ARN (EC2용)"
#   value       = aws_iam_instance_profile.main.arn
# }

