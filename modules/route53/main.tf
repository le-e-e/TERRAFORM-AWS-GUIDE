# ==============================================================================
# Route 53 모듈 - DNS 및 도메인 관리
# ==============================================================================
# Amazon Route 53은 DNS 서비스입니다.
# 주요 기능: 도메인 등록, DNS 라우팅, 헬스 체크
# ==============================================================================

resource "aws_route53_zone" "main" {
  name = var.zone_name
  tags = merge(var.tags, { Name = var.zone_name, Type = "Route53" })
}

output "zone_id" { value = aws_route53_zone.main.zone_id }
output "name_servers" { value = aws_route53_zone.main.name_servers }

