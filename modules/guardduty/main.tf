# ==============================================================================
# GuardDuty 모듈 - 위협 탐지 서비스
# ==============================================================================
# Amazon GuardDuty는 AWS 계정과 워크로드를 보호하는 위협 탐지 서비스입니다.
#
# GuardDuty 특징:
# - 지속적인 모니터링: VPC, DNS, CloudTrail 로그 분석
# - 위협 탐지: 악성 IP, 이상 행위, 무단 액세스 탐지
# - 머신러닝 기반: AWS와 타사 위협 인텔리전스 활용
# - 서버리스: 인프라 관리 불필요
#
# GuardDuty가 탐지하는 위협:
# - 무단 액세스 시도
# - 악성 IP 주소와의 통신
# - 데이터 유출 시도
# - 비정상적인 API 호출
# - 컴프로마이즈된 EC2 인스턴스
# - 암호화폐 채굴 활동
#
# GuardDuty 데이터 소스:
# - VPC Flow Logs: 네트워크 트래픽
# - DNS Logs: DNS 쿼리
# - CloudTrail Logs: API 호출
# - S3 Data Events: S3 객체 접근 (선택사항)
#
# GuardDuty 비용:
# - 첫 30일 무료 평가판
# - 이후 사용량 기반 과금 (분석한 데이터 볼륨 기준)
# ==============================================================================

# ==============================================================================
# 1. GuardDuty 디텍터 활성화
# ==============================================================================
# GuardDuty 디텍터는 리전별로 활성화됩니다.
#
# 디텍터 특징:
# - 리전별 독립적: 각 리전마다 별도로 활성화 필요
# - 멀티 계정 지원: 조직 단위로 중앙 관리 가능
# - 자동 업데이트: 위협 인텔리전스 자동 업데이트
#
# Finding Publishing Frequency:
# - FIFTEEN_MINUTES: 15분마다
# - ONE_HOUR: 1시간마다
# - SIX_HOURS: 6시간마다 (기본값)
# ==============================================================================
resource "aws_guardduty_detector" "main" {
  count = var.enable ? 1 : 0

  enable                       = true
  finding_publishing_frequency = var.finding_publishing_frequency

  # 데이터 소스 설정은 별도 리소스로 관리됩니다 (GuardDuty v2)
  # GuardDuty v2에서는 datasources 블록이 deprecated되었습니다
  # 필요한 경우 aws_guardduty_malware_protection_plan 등의 별도 리소스 사용

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-guardduty"
      Type = "GuardDuty"
    }
  )
}

# ==============================================================================
# 2. GuardDuty 필터 (선택사항)
# ==============================================================================
# GuardDuty 필터는 특정 Finding을 숨기거나 강조할 수 있습니다.
#
# 필터 사용 사례:
# - 허용된 IP 주소의 알림 억제
# - 특정 Finding 타입 강조
# - 개발 환경의 알림 억제
# ==============================================================================
# resource "aws_guardduty_filter" "main" {
#   name        = "${var.project_name}-filter"
#   action      = "ARCHIVE"  # 또는 "NOOP"
#   detector_id = aws_guardduty_detector.main[0].id
#   rank        = 1
# 
#   finding_criteria {
#     criterion {
#       field  = "severity"
#       equals = ["Low"]
#     }
#   }
# }

# ==============================================================================
# 3. GuardDuty 멤버 계정 초대 (선택사항, 조직 관리용)
# ==============================================================================
# GuardDuty는 AWS Organizations와 통합되어 멀티 계정 관리가 가능합니다.
# ==============================================================================
# resource "aws_guardduty_member" "main" {
#   account_id                 = "123456789012"
#   detector_id                = aws_guardduty_detector.main[0].id
#   email                      = "admin@example.com"
#   invite                     = true
#   disable_email_notification = false
# }

