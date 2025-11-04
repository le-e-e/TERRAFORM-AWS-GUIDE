# ==============================================================================
# Backup 모듈 - 중앙 집중식 백업 관리
# ==============================================================================
# AWS Backup은 여러 AWS 서비스의 백업을 중앙에서 관리합니다.
#
# Backup 특징:
# - 중앙 집중식 백업 관리
# - 자동 백업 스케줄링
# - 여러 서비스 지원 (EC2, EBS, RDS, DynamoDB 등)
# - 백업 정책 관리
# - 복원 자동화
#
# Backup 지원 서비스:
# - EC2, EBS
# - RDS, Aurora
# - DynamoDB
# - EFS
# - Storage Gateway
#
# Backup 사용 사례:
# - 규정 준수 요구사항 충족
# - 재해 복구
# - 데이터 보호
# - 백업 자동화
#
# Backup 비용:
# - 백업 스토리지: GB당 월 $0.095
# - 복원 작업: 복원된 데이터 GB당 과금
# ==============================================================================

resource "aws_backup_vault" "main" {
  name        = "${var.project_name}-${var.backup_vault_name}"
  kms_key_arn = null  # 또는 KMS 키 ARN

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.backup_vault_name}"
      Type = "Backup"
    }
  )
}

resource "aws_backup_plan" "main" {
  name = "${var.project_name}-${var.backup_plan_name}"

  rule {
    rule_name         = "${var.project_name}-backup-rule"
    target_vault_name = aws_backup_vault.main.name
    schedule          = var.schedule

    lifecycle {
      cold_storage_after = 90  # 90일 후 Cold Storage로 이동
      delete_after       = var.retention_days  # 보관 기간
    }

    # 백업 대상 선택
    # selection {
    #   resources = var.resources
    # }
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.backup_plan_name}"
      Type = "BackupPlan"
    }
  )
}

output "backup_plan_id" { value = aws_backup_plan.main.id }
output "backup_vault_arn" { value = aws_backup_vault.main.arn }

