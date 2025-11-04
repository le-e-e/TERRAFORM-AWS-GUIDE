# ==============================================================================
# CloudTrail 모듈 - API 활동 로깅 및 감사
# ==============================================================================
# AWS CloudTrail은 AWS 계정의 API 활동을 기록하는 서비스입니다.
#
# CloudTrail 특징:
# - API 활동 기록: 모든 AWS API 호출 기록
# - 감사 추적: 누가, 언제, 무엇을 했는지 추적
# - 규정 준수: SOC, PCI-DSS 등 규정 준수 지원
# - 보안 분석: GuardDuty, Security Hub와 통합
#
# CloudTrail 이벤트:
# - 관리 이벤트: 리소스 생성, 수정, 삭제
# - 데이터 이벤트: S3 객체 접근, Lambda 함수 호출 (선택사항)
#
# CloudTrail 로그 저장:
# - S3 버킷: 로그 파일 저장
# - CloudWatch Logs: 실시간 로그 스트리밍 (선택사항)
# - 암호화: S3 서버 측 암호화 또는 KMS
#
# CloudTrail 사용 사례:
# - 보안 감사
# - 규정 준수
# - 문제 해결
# - 보안 분석
# ==============================================================================

# ==============================================================================
# 1. CloudTrail S3 버킷 정책
# ==============================================================================
# CloudTrail이 S3 버킷에 로그를 쓸 수 있도록 권한을 부여해야 합니다.
# ==============================================================================
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

resource "aws_s3_bucket_policy" "cloudtrail" {
  bucket = var.s3_bucket_name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AWSCloudTrailAclCheck"
        Effect = "Allow"
        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }
        Action   = "s3:GetBucketAcl"
        Resource = "arn:aws:s3:::${var.s3_bucket_name}"
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = "arn:aws:cloudtrail:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:trail/${var.trail_name}"
          }
        }
      },
      {
        Sid    = "AWSCloudTrailWrite"
        Effect = "Allow"
        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }
        Action   = "s3:PutObject"
        Resource = "arn:aws:s3:::${var.s3_bucket_name}/*"
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = "arn:aws:cloudtrail:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:trail/${var.trail_name}"
            "s3:x-amz-acl"  = "bucket-owner-full-control"
          }
        }
      }
    ]
  })
}

# ==============================================================================
# 2. CloudTrail 생성
# ==============================================================================
# CloudTrail 트레일은 API 활동을 기록하는 설정입니다.
#
# 주요 속성:
# - name: 트레일 이름
# - s3_bucket_name: 로그를 저장할 S3 버킷
# - include_global_service_events: IAM, STS 등 글로벌 서비스 이벤트 포함
# - is_multi_region_trail: 모든 리전의 이벤트 기록
# - enable_log_file_validation: 로그 파일 무결성 검증
#
# 다중 리전 트레일:
# - 모든 리전의 이벤트를 자동으로 기록
# - 보안 강화 (리전별 트레일 설정 누락 방지)
# - 권장 설정
#
# 로그 파일 검증:
# - SHA-256 해시를 사용하여 로그 파일 무결성 검증
# - 로그 파일이 수정되었는지 확인 가능
# ==============================================================================
resource "aws_cloudtrail" "main" {
  name                          = "${var.project_name}-${var.trail_name}"
  s3_bucket_name                = var.s3_bucket_name
  include_global_service_events = var.include_global_service_events
  is_multi_region_trail         = var.is_multi_region_trail
  enable_logging                = var.enable_logging
  enable_log_file_validation    = var.enable_log_file_validation

  # CloudWatch Logs 통합 (선택사항)
  # cloud_watch_logs_group_arn = var.cloudwatch_logs_group_arn != "" ? var.cloudwatch_logs_group_arn : null
  # cloud_watch_logs_role_arn  = aws_iam_role.cloudtrail_cloudwatch.arn

  # 이벤트 선택기 (선택사항)
  # 데이터 이벤트 기록 (S3, Lambda 등)
  # event_selector {
  #   read_write_type                 = "All"
  #   include_management_events       = true
  #   exclude_management_event_sources = []
  # 
  #   data_resource {
  #     type   = "AWS::S3::Object"
  #     values = ["arn:aws:s3:::my-bucket/*"]
  #   }
  # }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.trail_name}"
      Type = "CloudTrail"
    }
  )

  depends_on = [aws_s3_bucket_policy.cloudtrail]
}

# ==============================================================================
# 3. CloudTrail CloudWatch Logs 역할 (선택사항)
# ==============================================================================
# CloudTrail이 CloudWatch Logs에 로그를 전송하려면 IAM 역할이 필요합니다.
# ==============================================================================
# resource "aws_iam_role" "cloudtrail_cloudwatch" {
#   name = "${var.project_name}-cloudtrail-cloudwatch-role"
# 
#   assume_role_policy = jsonencode({
#     Version = "2012-10-17"
#     Statement = [
#       {
#         Action = "sts:AssumeRole"
#         Effect = "Allow"
#         Principal = {
#           Service = "cloudtrail.amazonaws.com"
#         }
#       }
#     ]
#   })
# }
# 
# resource "aws_iam_role_policy" "cloudtrail_cloudwatch" {
#   role = aws_iam_role.cloudtrail_cloudwatch.id
# 
#   policy = jsonencode({
#     Version = "2012-10-17"
#     Statement = [
#       {
#         Effect = "Allow"
#         Action = [
#           "logs:CreateLogStream",
#           "logs:PutLogEvents"
#         ]
#         Resource = "${var.cloudwatch_logs_group_arn}:*"
#       }
#     ]
#   })
# }

