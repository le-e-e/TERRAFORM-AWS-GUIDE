# ==============================================================================
# SSM Parameter Store 모듈 - 파라미터 저장소
# ==============================================================================
# Systems Manager Parameter Store는 설정 데이터와 비밀 정보를 저장합니다.
# 무료, 암호화 지원, 버전 관리
# ==============================================================================

resource "aws_ssm_parameter" "main" {
  name  = "/${var.project_name}/${var.parameter_name}"
  type  = var.parameter_type
  value = var.parameter_value
  tags  = merge(var.tags, { Name = var.parameter_name, Type = "SSM" })
}

output "parameter_arn" { value = aws_ssm_parameter.main.arn }

