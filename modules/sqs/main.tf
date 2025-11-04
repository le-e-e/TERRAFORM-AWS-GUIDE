# ==============================================================================
# SQS 모듈 - 메시지 큐 서비스
# ==============================================================================
# Amazon SQS (Simple Queue Service)는 분산 메시지 큐 서비스입니다.
#
# SQS 특징:
# - 완전 관리형: 서버 관리 불필요
# - 무제한 처리량: 처리량 제한 없음
# - 자동 스케일링: 트래픽에 따라 자동 확장
# - 최소 1회 전달: 메시지가 최소 한 번 전달됨
#
# SQS 큐 타입:
# - Standard Queue: 높은 처리량, 무제한 처리량
# - FIFO Queue: 순서 보장, 정확히 한 번 전달
#
# SQS 사용 사례:
# - 마이크로서비스 간 통신
# - 작업 큐
# - 이벤트 드리븐 아키텍처
# - 버퍼링 및 부하 분산
# ==============================================================================

resource "aws_sqs_queue" "main" {
  name                      = "${var.project_name}-${var.queue_name}"
  visibility_timeout_seconds = var.visibility_timeout_seconds
  message_retention_seconds = var.message_retention_seconds

  # Dead Letter Queue 설정
  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq.arn
    maxReceiveCount     = var.max_receive_count
  })

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.queue_name}"
      Type = "SQS"
    }
  )
}

# Dead Letter Queue (DLQ)
resource "aws_sqs_queue" "dlq" {
  name                      = "${var.project_name}-${var.queue_name}-dlq"
  message_retention_seconds = 1209600  # 14일

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.queue_name}-dlq"
      Type = "SQS-DLQ"
    }
  )
}

output "queue_url" {
  value = aws_sqs_queue.main.url
}

output "queue_arn" {
  value = aws_sqs_queue.main.arn
}

