# ==============================================================================
# Shield 모듈 - DDoS 보호
# ==============================================================================
# AWS Shield는 DDoS 공격으로부터 보호하는 서비스입니다.
#
# Shield 타입:
# - Shield Standard: 모든 AWS 고객에게 자동 활성화 (무료)
# - Shield Advanced: 고급 보호 기능 (유료)
#
# Shield Standard 특징:
# - 자동 활성화
# - 기본 DDoS 보호
# - 무료
#
# Shield Advanced 특징:
# - 향상된 DDoS 보호
# - 24/7 지원
# - 비용 보호
# - 공격 인사이트
#
# Shield 사용 사례:
# - 웹 애플리케이션 보호
# - DDoS 공격 방어
# - 가용성 보장
#
# Shield 비용:
# - Standard: 무료
# - Advanced: 월 $3,000
# ==============================================================================

# Shield Standard는 자동 활성화되므로 별도 리소스 불필요
# Shield Advanced는 AWS Console에서 활성화 필요

# ==============================================================================
# Shield Advanced 보호 그룹 (선택사항)
# ==============================================================================
# Shield Advanced는 리소스 그룹 기반으로 보호를 제공합니다.
# ==============================================================================
# resource "aws_shield_protection_group" "main" {
#   protection_group_id = "${var.project_name}-protection-group"
#   aggregation         = "MAX"
#   pattern             = "ALL"
# 
#   resource_tags {
#     tags = var.tags
#   }
# }

output "shield_info" {
  value = "Shield Standard은 자동 활성화됩니다. Shield Advanced는 AWS Console에서 활성화하세요."
}

