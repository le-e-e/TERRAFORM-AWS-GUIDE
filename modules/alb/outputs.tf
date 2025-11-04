# ==============================================================================
# ALB 모듈 출력값 정의
# ==============================================================================

output "alb_id" {
  description = "ALB ID"
  value       = aws_lb.main.id
}

output "alb_arn" {
  description = "ALB ARN"
  value       = aws_lb.main.arn
}

output "alb_dns_name" {
  description = "ALB DNS 이름 (도메인 연결 시 사용)"
  value       = aws_lb.main.dns_name
}

output "alb_zone_id" {
  description = "ALB 호스팅 존 ID (Route 53 Alias 레코드용)"
  value       = aws_lb.main.zone_id
}

output "target_group_arn" {
  description = "타겟 그룹 ARN"
  value       = aws_lb_target_group.main.arn
}

output "target_group_id" {
  description = "타겟 그룹 ID"
  value       = aws_lb_target_group.main.id
}

