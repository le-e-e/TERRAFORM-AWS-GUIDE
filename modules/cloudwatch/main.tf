# ==============================================================================
# CloudWatch 모듈 - 모니터링 및 로깅 서비스
# ==============================================================================
# Amazon CloudWatch는 AWS 리소스와 애플리케이션을 모니터링하는 서비스입니다.
#
# CloudWatch 주요 기능:
# - 메트릭 수집: CPU, 메모리, 네트워크 등 리소스 메트릭
# - 로그 수집: 애플리케이션 및 시스템 로그
# - 알람 설정: 임계값 초과 시 알림
# - 대시보드: 시각화 대시보드
# - 이벤트: 스케줄 또는 이벤트 기반 자동화
#
# CloudWatch 메트릭:
# - 기본 메트릭: AWS 서비스가 자동으로 제공
# - 커스텀 메트릭: 애플리케이션에서 직접 전송
# - 고해상도 메트릭: 1초 간격 메트릭
#
# CloudWatch Logs:
# - 로그 그룹: 로그 스트림의 컨테이너
# - 로그 스트림: 실제 로그 데이터
# - 로그 보관: S3, Glacier로 아카이브
# - 로그 인사이트: 로그 검색 및 분석
#
# CloudWatch 알람:
# - 메트릭 기반 알람
# - 복합 알람 (여러 메트릭 결합)
# - SNS, Lambda 등으로 알림 전송
# ==============================================================================

# ==============================================================================
# 1. CloudWatch Logs 그룹 생성
# ==============================================================================
# 로그 그룹은 로그 스트림을 그룹화하는 컨테이너입니다.
#
# 로그 그룹 특징:
# - 리소스별 또는 애플리케이션별로 그룹화
# - 보관 기간 설정
# - 암호화 지원
# - Kinesis, Lambda 등으로 스트리밍 가능
#
# 보관 기간:
# - 1일, 3일, 5일, 7일, 14일, 30일, 60일, 90일, 120일, 150일, 180일, 365일, 400일, 545일, 731일, 무제한
# - 보관 기간 이후 자동 삭제
# - S3로 아카이브하여 장기 보관 가능
# ==============================================================================
resource "aws_cloudwatch_log_group" "main" {
  name              = var.log_group_name
  retention_in_days = var.retention_in_days

  # KMS 암호화 (선택사항)
  # kms_key_id = "arn:aws:kms:region:account:key/key-id"

  tags = merge(
    var.tags,
    {
      Name = var.log_group_name
      Type = "CloudWatchLogs"
    }
  )
}

# ==============================================================================
# 2. CloudWatch 메트릭 알람 생성
# ==============================================================================
# 메트릭 알람은 메트릭 값을 모니터링하고 임계값을 초과하면 알림을 보냅니다.
#
# 알람 구성 요소:
# - 메트릭: 모니터링할 메트릭 (예: CPUUtilization)
# - 통계: 평균, 최대, 최소, 합계, 샘플 수
# - 기간: 메트릭 평가 기간 (초)
# - 평가 기간: 몇 개의 기간 동안 평가할지
# - 임계값: 알람을 트리거할 값
# - 비교 연산자: GreaterThanThreshold, LessThanThreshold 등
#
# 알람 상태:
# - OK: 정상
# - ALARM: 임계값 초과
# - INSUFFICIENT_DATA: 데이터 부족
#
# 알람 액션:
# - SNS 토픽으로 알림 전송
# - Auto Scaling 정책 실행
# - Lambda 함수 호출
# ==============================================================================
resource "aws_cloudwatch_metric_alarm" "main" {
  for_each = {
    for alarm in var.metric_alarms : alarm.alarm_name => alarm
  }

  alarm_name          = each.value.alarm_name
  comparison_operator = each.value.comparison_operator
  evaluation_periods  = each.value.evaluation_periods
  metric_name         = each.value.metric_name
  namespace           = each.value.namespace
  period              = each.value.period
  statistic           = each.value.statistic
  threshold           = each.value.threshold
  alarm_description   = each.value.alarm_description
  alarm_actions       = each.value.alarm_actions

  tags = merge(
    var.tags,
    {
      Name = each.value.alarm_name
      Type = "CloudWatchAlarm"
    }
  )
}

# ==============================================================================
# 3. CloudWatch 대시보드 (선택사항)
# ==============================================================================
# CloudWatch 대시보드는 메트릭을 시각화하는 대시보드입니다.
# ==============================================================================
# resource "aws_cloudwatch_dashboard" "main" {
#   dashboard_name = "${var.project_name}-dashboard"
# 
#   dashboard_body = jsonencode({
#     widgets = [
#       {
#         type   = "metric"
#         x      = 0
#         y      = 0
#         width  = 12
#         height = 6
# 
#         properties = {
#           metrics = [
#             ["AWS/EC2", "CPUUtilization", "InstanceId", "i-1234567890abcdef0"]
#           ]
#           period = 300
#           stat   = "Average"
#           region = "ap-northeast-2"
#           title  = "EC2 CPU Utilization"
#         }
#       }
#     ]
#   })
# }

