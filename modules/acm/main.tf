# ==============================================================================
# ACM 모듈 - SSL/TLS 인증서 관리
# ==============================================================================
# AWS Certificate Manager는 SSL/TLS 인증서를 무료로 발급하고 관리합니다.
# 사용 사례: HTTPS 웹사이트, API Gateway, CloudFront
# ==============================================================================

resource "aws_acm_certificate" "main" {
  domain_name       = var.domain_name
  validation_method = var.validation_method

  # 추가 도메인 (와일드카드 등)
  # subject_alternative_names = ["*.example.com"]

  tags = merge(var.tags, { Name = "${var.project_name}-${var.domain_name}", Type = "ACM" })

  lifecycle {
    create_before_destroy = true
  }
}

output "certificate_arn" { value = aws_acm_certificate.main.arn }

