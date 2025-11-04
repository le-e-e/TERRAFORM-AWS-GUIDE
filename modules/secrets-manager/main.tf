# ==============================================================================
# Secrets Manager 모듈 - 비밀 정보 관리
# ==============================================================================
# AWS Secrets Manager는 비밀 정보를 안전하게 저장하고 관리합니다.
# 자동 로테이션, 암호화, 접근 제어 지원
# ==============================================================================

resource "aws_secretsmanager_secret" "main" {
  name = "${var.project_name}-${var.secret_name}"
  tags = merge(var.tags, { Name = "${var.project_name}-${var.secret_name}", Type = "SecretsManager" })
}

resource "aws_secretsmanager_secret_version" "main" {
  secret_id     = aws_secretsmanager_secret.main.id
  secret_string = var.secret_string
}

output "secret_arn" { value = aws_secretsmanager_secret.main.arn }

