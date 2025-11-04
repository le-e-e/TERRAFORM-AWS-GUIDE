# ==============================================================================
# MQ 모듈 - 메시지 브로커 서비스
# ==============================================================================
# Amazon MQ는 Apache ActiveMQ와 RabbitMQ를 제공하는 관리형 메시지 브로커입니다.
#
# MQ 특징:
# - 완전 관리형 메시지 브로커
# - Apache ActiveMQ 지원
# - RabbitMQ 지원
# - 기존 애플리케이션과 호환 (코드 변경 최소화)
# - 고가용성 (다중 AZ)
#
# MQ 사용 사례:
# - 메시지 지향 미들웨어 (MOM)
# - 기존 애플리케이션 마이그레이션
# - 엔터프라이즈 메시징
# - 메시지 큐 프로토콜 필요 시
#
# MQ vs SQS:
# - MQ: 표준 메시징 프로토콜 (AMQP, MQTT, OpenWire 등)
# - SQS: AWS 네이티브 서비스 (더 간단, 더 저렴)
#
# MQ 비용:
# - 시간당 $0.046 (mq.t3.micro)
# - 스토리지: GB당 월 $0.10
# ==============================================================================

resource "aws_mq_broker" "main" {
  broker_name        = "${var.project_name}-${var.broker_name}"
  engine_type        = var.engine_type
  engine_version     = var.engine_version
  host_instance_type = var.host_instance_type

  # 사용자 설정
  user {
    username = var.username
    password = var.password
  }

  # 네트워크 설정
  subnet_ids        = var.subnet_ids
  security_groups   = var.security_group_ids

  # 고가용성 설정
  deployment_mode = "SINGLE_INSTANCE"  # 또는 "ACTIVE_STANDBY_MULTI_AZ"

  # 자동 패치
  auto_minor_version_upgrade = true

  # 암호화
  encryption_options {
    kms_key_id        = null  # AWS 관리 키 또는 커스텀 KMS 키
    use_aws_owned_key = true
  }

  # 로그 설정
  logs {
    general = true  # 일반 로그
    audit   = false  # 감사 로그
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.broker_name}"
      Type = "MQ"
    }
  )
}

output "broker_id" { value = aws_mq_broker.main.id }
output "broker_arn" { value = aws_mq_broker.main.arn }
output "broker_endpoints" { value = aws_mq_broker.main.instances[0].endpoints }

