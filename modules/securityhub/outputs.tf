# ==============================================================================
# Security Hub 모듈 출력값 정의
# ==============================================================================

output "securityhub_account_id" {
  description = "Security Hub 계정 ID"
  value       = var.enable ? aws_securityhub_account.main[0].id : null
}

