# ==============================================================================
# Budget 모듈 - 비용 관리 및 예산 설정
# ==============================================================================
# AWS Budgets는 비용과 사용량을 추적하고 예산을 관리합니다.
#
# Budget 특징:
# - 비용 추적
# - 예산 알림
# - 사용량 추적
# - 예약 인스턴스 추적
# - 자동 예산 조정
#
# Budget 타입:
# - Cost Budget: 비용 기반
# - Usage Budget: 사용량 기반
# - RI Utilization Budget: 예약 인스턴스 활용도
# - RI Coverage Budget: 예약 인스턴스 커버리지
#
# Budget 사용 사례:
# - 비용 모니터링
# - 예산 초과 방지
# - 비용 알림
# - 비용 최적화
#
# Budget 비용:
# - 무료 (월 2개 예산)
# - 추가 예산: 월 $0.02
# ==============================================================================

resource "aws_budgets_budget" "main" {
  name              = "${var.project_name}-${var.budget_name}"
  budget_type       = "COST"
  limit_amount      = var.budget_limit_amount
  limit_unit        = var.budget_limit_unit
  time_period_start = var.time_period_start != "" ? var.time_period_start : formatdate("YYYY-MM-01", timestamp())
  time_period_end   = var.time_period_end != "" ? var.time_period_end : "2087-06-15_00:00"
  time_unit         = "MONTHLY"

  # 알림 설정
  dynamic "notification" {
    for_each = var.subscriber_email != "" ? [1] : []
    content {
      comparison_operator        = "GREATER_THAN"
      threshold                  = var.threshold_percentage
      threshold_type            = "PERCENTAGE"
      notification_type         = "ACTUAL"
      subscriber_email_addresses = [var.subscriber_email]
    }
  }

  # 필터 (선택사항)
  # cost_filters = {
  #   TagKeyValue = ["Environment$production"]
  # }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.budget_name}"
      Type = "Budget"
    }
  )
}

output "budget_id" { value = aws_budgets_budget.main.id }
output "budget_arn" { value = aws_budgets_budget.main.arn }

