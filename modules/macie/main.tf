# ==============================================================================
# Macie 모듈 - 데이터 보안 및 개인정보 보호
# ==============================================================================
# Amazon Macie는 S3에 저장된 데이터를 자동으로 발견, 분류, 보호합니다.
#
# Macie 특징:
# - 자동 데이터 발견
# - 개인정보 식별 (PII)
# - 데이터 분류
# - 보안 위험 알림
# - 규정 준수 지원
#
# Macie가 발견하는 데이터:
# - 신용카드 번호
# - 이메일 주소
# - 전화번호
# - 주소
# - 기타 개인정보
#
# Macie 사용 사례:
# - 데이터 보안 강화
# - 규정 준수 (GDPR, PCI-DSS 등)
# - 개인정보 보호
# - 데이터 분류
#
# Macie 비용:
# - S3 버킷당 월 $0.10
# - 스캔한 데이터 GB당 $1
# ==============================================================================

resource "aws_macie2_account" "main" {
  count = var.enable ? 1 : 0

  # Macie는 계정 레벨에서 활성화
  # 각 리전마다 별도로 활성화 필요

  finding_publishing_frequency = "FIFTEEN_MINUTES"  # 또는 ONE_HOUR, SIX_HOURS
  status                       = "ENABLED"
}

# ==============================================================================
# Macie S3 버킷 분류 작업 (선택사항)
# ==============================================================================
# Macie는 S3 버킷을 자동으로 분류하고 모니터링합니다.
# ==============================================================================
# resource "aws_macie2_classification_job" "main" {
#   job_type = "ONE_TIME"  # 또는 SCHEDULED
#   name     = "${var.project_name}-classification-job"
# 
#   s3_job_definition {
#     bucket_definitions {
#       account_id = data.aws_caller_identity.current.account_id
#       buckets    = ["my-bucket-name"]
#     }
#   }
# }

output "macie_account_status" {
  value = var.enable ? "Macie 활성화됨" : "Macie 비활성화됨"
}

