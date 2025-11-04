# ==============================================================================
# GuardDuty 모듈 출력값 정의
# ==============================================================================

output "detector_id" {
  description = "GuardDuty 디텍터 ID"
  value       = var.enable ? aws_guardduty_detector.main[0].id : null
}

