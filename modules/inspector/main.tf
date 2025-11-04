# ==============================================================================
# Inspector 모듈 - 취약점 평가
# ==============================================================================
# Amazon Inspector는 AWS 리소스의 보안 취약점을 자동으로 평가합니다.
#
# Inspector 특징:
# - 자동 취약점 평가
# - EC2 인스턴스 스캔
# - 컨테이너 이미지 스캔
# - Lambda 함수 스캔
# - 취약점 보고서
#
# Inspector 평가 타입:
# - Network Reachability: 네트워크 구성 취약점
# - Host Assessment: 운영체제 취약점
# - Common Vulnerabilities and Exposures (CVE): 알려진 취약점
#
# Inspector 사용 사례:
# - 보안 취약점 탐지
# - 규정 준수 확인
# - 보안 강화
# - 지속적인 모니터링
#
# Inspector 비용:
# - 평가당 과금
# - 프리티어: 첫 250 평가 무료
# ==============================================================================

# Inspector v2 (최신 버전)
resource "aws_inspector2_enabler" "main" {
  count = var.enable ? 1 : 0

  account_ids    = [data.aws_caller_identity.current.account_id]
  resource_types = ["EC2", "ECR", "LAMBDA"]
}

# ==============================================================================
# Inspector 평가 타겟 (v1, 선택사항)
# ==============================================================================
# 평가 타겟은 평가할 리소스 그룹을 정의합니다.
# ==============================================================================
# resource "aws_inspector_assessment_target" "main" {
#   name               = "${var.project_name}-${var.assessment_target_name}"
#   resource_group_arn = aws_inspector_resource_group.main.arn
# }

data "aws_caller_identity" "current" {}

output "inspector_status" {
  value = var.enable ? "Inspector 활성화됨" : "Inspector 비활성화됨"
}

