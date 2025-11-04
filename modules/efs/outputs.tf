# ==============================================================================
# EFS 모듈 출력값 정의
# ==============================================================================

output "file_system_id" {
  description = "EFS 파일 시스템 ID"
  value       = aws_efs_file_system.main.id
}

output "file_system_arn" {
  description = "EFS 파일 시스템 ARN"
  value       = aws_efs_file_system.main.arn
}

output "file_system_dns_name" {
  description = "EFS 파일 시스템 DNS 이름 (마운트 시 사용)"
  value       = aws_efs_file_system.main.dns_name
}

output "mount_target_ids" {
  description = "EFS 마운트 타겟 ID 리스트"
  value       = aws_efs_mount_target.main[*].id
}

