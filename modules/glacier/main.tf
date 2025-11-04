# ==============================================================================
# Glacier 모듈 - 아카이브 스토리지
# ==============================================================================
# Amazon S3 Glacier는 장기 데이터 아카이브를 위한 저렴한 스토리지 서비스입니다.
#
# Glacier 특징:
# - 매우 저렴한 아카이브 스토리지
# - 데이터 검색 시간: 1-5분 (Expedited), 3-5시간 (Standard), 5-12시간 (Bulk)
# - 내구성: 99.999999999% (11개 9)
# - 암호화 지원
#
# Glacier 스토리지 클래스:
# - Instant Retrieval: 즉시 검색 (1-5분)
# - Flexible Retrieval: 유연한 검색 (3-5시간 또는 5-12시간)
# - Deep Archive: 최저 비용 (12시간)
#
# Glacier 사용 사례:
# - 장기 데이터 백업
# - 규정 준수 아카이브
# - 재해 복구
# - 로그 아카이브
#
# Glacier 비용:
# - 스토리지: GB당 월 $0.004 (Deep Archive)
# - 검색: 검색 타입별 다름
# ==============================================================================

resource "aws_glacier_vault" "main" {
  name = "${var.project_name}-${var.vault_name}"

  # 알림 설정 (선택사항)
  notification {
    sns_topic = aws_sns_topic.glacier.arn
    events    = ["ArchiveRetrievalCompleted", "InventoryRetrievalCompleted"]
  }

  # 액세스 정책 (선택사항)
  access_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = { AWS = "*" }
      Action   = "glacier:InitiateJob"
      Resource = "arn:aws:glacier:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:vaults/${var.project_name}-${var.vault_name}"
    }]
  })

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.vault_name}"
      Type = "Glacier"
    }
  )
}

resource "aws_sns_topic" "glacier" {
  name = "${var.project_name}-glacier-notifications"
}

data "aws_region" "current" {}
data "aws_caller_identity" "current" {}

output "vault_arn" { value = aws_glacier_vault.main.arn }

