# ==============================================================================
# Security Hub 모듈 - 보안 자동화 및 중앙 집중식 관리
# ==============================================================================
# AWS Security Hub는 보안 상태를 중앙에서 관리하고 자동으로 평가합니다.
#
# Security Hub 특징:
# - 중앙 집중식 보안 관리: 여러 AWS 서비스의 보안 상태 통합
# - 자동화된 보안 검사: AWS 보안 모범 사례 자동 확인
# - 통합 알림: GuardDuty, Inspector, Macie 등과 통합
# - 보안 표준 준수: CIS AWS Foundations, PCI-DSS 등
#
# Security Hub가 통합하는 서비스:
# - GuardDuty: 위협 탐지
# - Amazon Inspector: 취약점 평가
# - Amazon Macie: 데이터 보안
# - AWS Config: 규정 준수 확인
# - IAM Access Analyzer: 권한 분석
#
# Security Hub Finding:
# - 보안 이슈를 Finding으로 통합 관리
# - 심각도별 분류 (Critical, High, Medium, Low, Informational)
# - 자동 수집 및 정리
#
# Security Hub 비용:
# - 첫 100일 무료 평가판
# - 이후 Finding 당 과금
# ==============================================================================

# ==============================================================================
# 1. Security Hub 활성화
# ==============================================================================
# Security Hub는 리전별로 활성화됩니다.
#
# 주요 기능:
# - 보안 표준 자동 활성화
# - Finding 자동 수집
# - 보안 점수 계산
# - 커스텀 인사이트 생성
# ==============================================================================
resource "aws_securityhub_account" "main" {
  count = var.enable ? 1 : 0

  enable_default_standards = var.enable_default_standards
}

# ==============================================================================
# 2. Security Hub 표준 구독 (선택사항)
# ==============================================================================
# Security Hub는 여러 보안 표준을 지원합니다.
#
# 지원하는 표준:
# - AWS Foundational Security Best Practices
# - CIS AWS Foundations Benchmark
# - PCI-DSS
# - NIST 800-53
#
# 표준 구독:
# - 각 표준을 구독하여 자동 검사 활성화
# - 여러 표준을 동시에 구독 가능
# ==============================================================================
# resource "aws_securityhub_standards_subscription" "cis" {
#   count = var.enable ? 1 : 0
# 
#   standards_arn = "arn:aws:securityhub:${data.aws_region.current.name}::standards/cis-aws-foundations-benchmark/v/1.2.0"
#   depends_on    = [aws_securityhub_account.main]
# }

