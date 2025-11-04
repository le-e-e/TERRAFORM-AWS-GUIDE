# ==============================================================================
# SNS 모듈 - 알림 및 메시징 서비스
# ==============================================================================
# Amazon SNS (Simple Notification Service)는 메시지 발행-구독 서비스입니다.
#
# SNS 특징:
# - 발행-구독 모델: 하나의 메시지를 여러 구독자에게 전송
# - 다양한 전송 프로토콜: 이메일, SMS, HTTP/HTTPS, Lambda, SQS 등
# - 자동 재시도: 실패한 메시지 자동 재시도
# - 필터링: 메시지 속성 기반 필터링
#
# SNS 사용 사례:
# - 알림 전송 (이메일, SMS)
# - 모니터링 알람
# - 애플리케이션 이벤트 발행
# - 마이크로서비스 간 통신
# ==============================================================================

resource "aws_sns_topic" "main" {
  name         = "${var.project_name}-${var.topic_name}"
  display_name = var.display_name != "" ? var.display_name : null

  # FIFO 토픽 (선택사항)
  # fifo_topic = true  # 메시지 순서 보장

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.topic_name}"
      Type = "SNS"
    }
  )
}

# 이메일 구독
resource "aws_sns_topic_subscription" "email" {
  for_each = toset(var.email_subscriptions)

  topic_arn = aws_sns_topic.main.arn
  protocol  = "email"
  endpoint  = each.value
}

output "topic_arn" {
  value = aws_sns_topic.main.arn
}

