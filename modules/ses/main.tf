# ==============================================================================
# SES 모듈 - 이메일 발송 서비스
# ==============================================================================
# Amazon SES (Simple Email Service)는 이메일을 발송하는 서비스입니다.
#
# SES 특징:
# - 저렴한 이메일 발송
# - 높은 전달률
# - 이메일 검증
# - 바운스/컴플레인 처리
# - 템플릿 지원
#
# SES 사용 사례:
# - 트랜잭션 이메일 (주문 확인 등)
# - 마케팅 이메일
# - 알림 이메일
# - 뉴스레터
#
# SES Sandbox:
# - 처음에는 샌드박스 모드 (검증된 이메일로만 발송)
# - 프로덕션 모드로 전환 필요
#
# SES 비용:
# - 1,000개 이메일당 $0.10
# - 프리티어: 월 62,000개 이메일 무료
# ==============================================================================

# 도메인 또는 이메일 주소 검증
resource "aws_ses_domain_identity" "main" {
  count = var.email_identity == "" ? 1 : 0
  domain = var.domain_name
}

resource "aws_ses_email_identity" "main" {
  count = var.email_identity != "" ? 1 : 0
  email = var.email_identity
}

# DKIM 서명 활성화 (이메일 인증)
resource "aws_ses_domain_dkim" "main" {
  count  = var.email_identity == "" ? 1 : 0
  domain = aws_ses_domain_identity.main[0].domain
}

# 이메일 수신 설정 (선택사항)
# resource "aws_ses_receipt_rule_set" "main" {
#   rule_set_name = "${var.project_name}-rule-set"
# }

output "domain_identity_arn" {
  value = var.email_identity == "" ? aws_ses_domain_identity.main[0].arn : null
}

output "dkim_tokens" {
  value = var.email_identity == "" ? aws_ses_domain_dkim.main[0].dkim_tokens : null
}

