# ==============================================================================
# AWS Config 모듈 - 리소스 구성 기록 및 규정 준수 평가
# ==============================================================================
# AWS Config는 AWS 리소스의 구성을 기록하고 규정 준수를 평가합니다.
#
# AWS Config 특징:
# - 리소스 구성 기록: 리소스의 현재 및 이전 구성 기록
# - 규정 준수 평가: 보안 정책 및 규정 준수 확인
# - 구성 변경 추적: 리소스 변경 이력 추적
# - 자동 수정: 규정 위반 시 자동 수정 (선택사항)
#
# AWS Config 규칙:
# - 관리형 규칙: AWS에서 제공하는 사전 정의된 규칙
# - 커스텀 규칙: Lambda 함수로 작성한 커스텀 규칙
#
# AWS Config 사용 사례:
# - 보안 정책 준수 확인
# - 리소스 변경 감사
# - 규정 준수 보고서 생성
# - 자동 수정 작업
# ==============================================================================

# ==============================================================================
# 1. AWS Config 리코더 활성화
# ==============================================================================
# Config 리코더는 리소스 구성을 기록합니다.
#
# 리코더 특징:
# - 리전별로 활성화 필요
# - 모든 리소스 또는 특정 리소스 타입만 기록 가능
# - S3 버킷에 스냅샷 저장
# ==============================================================================
resource "aws_config_configuration_recorder" "main" {
  count = var.enable ? 1 : 0

  name     = "${var.project_name}-config-recorder"
  role_arn = aws_iam_role.config[0].arn

  recording_group {
    all_supported                 = true  # 모든 리소스 타입 기록
    include_global_resource_types = true  # 글로벌 리소스(IAM 등) 포함
  }

  depends_on = [aws_config_delivery_channel.main]
}

# ==============================================================================
# 2. AWS Config 배달 채널
# ==============================================================================
# 배달 채널은 Config 스냅샷을 S3에 전달하는 설정입니다.
# ==============================================================================
resource "aws_config_delivery_channel" "main" {
  count = var.enable ? 1 : 0

  name           = "${var.project_name}-delivery-channel"
  s3_bucket_name = var.delivery_channel_s3_bucket != "" ? var.delivery_channel_s3_bucket : var.s3_bucket_name

  # S3 키 접두사 (선택사항)
  s3_key_prefix = "config"

  # 스냅샷 배달 빈도
  snapshot_delivery_properties {
    delivery_frequency = "TwentyFour_Hours"  # 24시간마다
  }
}

# ==============================================================================
# 3. AWS Config IAM 역할
# ==============================================================================
# Config 리코더가 S3에 스냅샷을 저장하기 위한 권한이 필요합니다.
# ==============================================================================
resource "aws_iam_role" "config" {
  count = var.enable ? 1 : 0

  name = "${var.project_name}-config-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "config.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "config" {
  count = var.enable ? 1 : 0

  role       = aws_iam_role.config[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/ConfigRole"
}

# ==============================================================================
# 4. AWS Config 규칙 예제 (선택사항)
# ==============================================================================
# Config 규칙은 리소스 구성을 평가하는 규칙입니다.
# ==============================================================================
# resource "aws_config_config_rule" "example" {
#   name = "${var.project_name}-example-rule"
# 
#   source {
#     owner             = "AWS"
#     source_identifier = "S3_BUCKET_VERSIONING_ENABLED"  # S3 버전 관리 활성화 확인
#   }
# 
#   depends_on = [aws_config_configuration_recorder.main]
# }

