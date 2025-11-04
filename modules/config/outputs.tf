# ==============================================================================
# AWS Config 모듈 출력값 정의
# ==============================================================================

output "config_recorder_id" {
  description = "Config 리코더 ID"
  value       = var.enable ? aws_config_configuration_recorder.main[0].id : null
}

