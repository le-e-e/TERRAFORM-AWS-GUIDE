# ==============================================================================
# EventBridge 모듈 - 이벤트 기반 아키텍처
# ==============================================================================
# Amazon EventBridge는 이벤트 기반 애플리케이션을 구축하는 서비스입니다.
#
# EventBridge 특징:
# - 이벤트 버스: 이벤트 라우팅
# - 규칙 기반 라우팅: 조건에 따라 타겟으로 라우팅
# - 스케줄 기반 실행: cron 표현식으로 스케줄 실행
# - AWS 서비스 통합: 다양한 AWS 서비스 이벤트 수신
#
# EventBridge 사용 사례:
# - 스케줄 작업 (cron 작업)
# - 이벤트 드리븐 아키텍처
# - 마이크로서비스 간 통신
# - 자동화 워크플로우
# ==============================================================================

resource "aws_cloudwatch_event_rule" "main" {
  name                = "${var.project_name}-${var.rule_name}"
  description         = "EventBridge 규칙: ${var.rule_name}"

  # 스케줄 표현식 또는 이벤트 패턴 중 하나만 사용
  schedule_expression = var.schedule_expression != "" ? var.schedule_expression : null
  event_pattern       = var.event_pattern != "" ? var.event_pattern : null

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.rule_name}"
      Type = "EventBridge"
    }
  )
}

resource "aws_cloudwatch_event_target" "main" {
  rule      = aws_cloudwatch_event_rule.main.name
  target_id = "${var.project_name}-target"
  arn       = var.target_arn
}

output "rule_arn" {
  value = aws_cloudwatch_event_rule.main.arn
}

