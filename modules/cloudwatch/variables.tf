# ==============================================================================
# CloudWatch 모듈 변수 정의 파일
# ==============================================================================
# 이 파일은 CloudWatch 모듈에서 사용할 변수들을 정의합니다.
# CloudWatch는 AWS의 모니터링 및 관찰 서비스입니다.
# ==============================================================================

# ==============================================================================
# 프로젝트 이름 (project_name)
# ==============================================================================
# 모든 리소스의 이름에 사용되는 기본 프로젝트 이름입니다.
#
# 사용 목적:
# - 로그 그룹 이름 생성
# - 알람 이름 생성
# - 리소스 그룹화 및 관리
#
# 예시:
# - "my-web-app"
# - "monitoring-service"
# ==============================================================================
variable "project_name" {
  description = "프로젝트 이름 (모든 리소스 이름의 접두사로 사용)"
  type        = string
  
  # 필수 변수이므로 default 값이 없습니다
}

# ==============================================================================
# 로그 그룹 이름 (log_group_name)
# ==============================================================================
# 생성할 CloudWatch Logs 그룹의 이름입니다.
#
# CloudWatch Logs란?
# - 애플리케이션 로그를 중앙에서 수집 및 관리
# - 로그 검색 및 분석
# - 로그 보관 및 보존
# - 다른 서비스(EC2, Lambda, ECS 등)와 통합
#
# 로그 그룹 이름 규칙:
# - 영문자, 숫자, 하이픈(-), 언더스코어(_), 슬래시(/) 사용 가능
# - 최대 512자
# - 의미 있는 이름 사용 권장
#
# 예시:
# - "/aws/lambda/my-function"
# - "/aws/ecs/my-service"
# - "/my-app/application"
#
# 계층적 이름:
# - 슬래시(/)로 계층 구분
# - 예: /aws/lambda/my-function
#   * /aws: AWS 서비스
#   * /lambda: 서비스 타입
#   * /my-function: 리소스 이름
#
# 주의사항:
# - 로그 그룹 이름은 변경 불가 (삭제 후 재생성 필요)
# - 같은 리전 내에서 고유해야 함
# - 슬래시(/)로 시작하는 계층적 이름 권장
# ==============================================================================
variable "log_group_name" {
  description = "CloudWatch Logs 그룹 이름 (예: '/aws/lambda/my-function', 계층적 이름 권장)"
  type        = string
  
  # 필수 변수이므로 default 값이 없습니다
}

# ==============================================================================
# 로그 보관 기간 (retention_in_days)
# ==============================================================================
# 로그를 CloudWatch Logs에 보관할 기간입니다 (일 단위).
#
# 로그 보관 기간이란?
# - 로그가 CloudWatch Logs에 남아있는 최대 시간
# - 이 기간을 초과하면 자동 삭제
# - 비용 절감 및 관리 용이
#
# 보관 기간 옵션:
# - 1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1827, 3653일
# - 또는 영구 보관 (Never Expire)
# - 기본값: 7일
#
# 보관 기간 선택 가이드:
# 1. 짧은 보관 (1-7일)
#    - 개발/테스트 환경
#    - 비용 절감
#    - 기본값: 7일
#
# 2. 중간 보관 (7-30일)
#    - 일반적인 프로덕션 환경
#    - 대부분의 경우
#
# 3. 긴 보관 (30-365일)
#    - 중요 로그
#    - 규정 준수 요구사항
#    - 감사 추적
#
# 4. 영구 보관
#    - 규정 준수 필수
#    - 장기 분석 필요
#    - 비용 증가
#
# 비용:
# - 로그 저장 비용: GB당 월 $0.50
# - 보관 기간이 길수록 비용 증가
# - 예: 100GB 로그, 7일 보관 = 약 $3.50
# - 예: 100GB 로그, 365일 보관 = 약 $182.50
#
# 권장:
# - 개발 환경: 7일 (기본값)
# - 프로덕션: 30일
# - 중요 로그: 90-365일
# - 규정 준수: 영구 보관
#
# 주의사항:
# - 보관 기간을 초과하면 로그 자동 삭제
# - 중요한 로그는 S3로 아카이브 권장
# - 비용과 보관 기간 균형 고려
# ==============================================================================
variable "retention_in_days" {
  description = "로그 보관 기간 (일, 기본값: 7일, 프로덕션: 30일 권장, 비용 고려)"
  type        = number
  default     = 7  # 기본값: 7일 (개발 환경, 비용 절감)
}

# ==============================================================================
# 메트릭 알람 설정 (metric_alarms)
# ==============================================================================
# 생성할 CloudWatch 알람들의 설정 리스트입니다 (선택사항).
#
# CloudWatch 알람이란?
# - 메트릭을 모니터링하고 임계값을 초과하면 알림 전송
# - SNS, Lambda 등으로 알림 전송
# - 자동 조치 실행
#
# 알람 설정 구조:
# - alarm_name: 알람 이름 (필수)
# - metric_name: 메트릭 이름 (필수)
# - namespace: 메트릭 네임스페이스 (필수)
# - statistic: 통계 유형 (필수)
# - period: 평가 기간 (초, 필수)
# - evaluation_periods: 평가 기간 수 (필수)
# - threshold: 임계값 (필수)
# - comparison_operator: 비교 연산자 (필수)
# - alarm_description: 알람 설명 (선택사항)
# - alarm_actions: 알림 전송 대상 ARN 리스트 (선택사항)
#
# 통계 유형 (statistic):
# - "Average": 평균값
# - "Sum": 합계
# - "Minimum": 최소값
# - "Maximum": 최대값
# - "SampleCount": 샘플 수
#
# 비교 연산자 (comparison_operator):
# - "GreaterThanThreshold": 임계값 초과
# - "GreaterThanOrEqualToThreshold": 임계값 이상
# - "LessThanThreshold": 임계값 미만
# - "LessThanOrEqualToThreshold": 임계값 이하
#
# 예시:
# metric_alarms = [
#   {
#     alarm_name          = "high-cpu-usage"
#     metric_name         = "CPUUtilization"
#     namespace           = "AWS/EC2"
#     statistic           = "Average"
#     period              = 300  # 5분
#     evaluation_periods  = 2
#     threshold           = 80
#     comparison_operator = "GreaterThanThreshold"
#     alarm_description   = "CPU 사용률이 80%를 초과함"
#     alarm_actions       = ["arn:aws:sns:region:account-id:my-topic"]
#   }
# ]
#
# 주의사항:
# - 알람은 생성 후 수정 가능
# - alarm_actions는 SNS 토픽 ARN 또는 Lambda 함수 ARN
# - 여러 알람 동시 생성 가능
# ==============================================================================
variable "metric_alarms" {
  description = "CloudWatch 알람 설정 리스트 (선택사항, 메트릭 모니터링 및 알림 전송)"
  type = list(object({
    alarm_name          = string  # 알람 이름
    metric_name         = string  # 메트릭 이름
    namespace           = string  # 메트릭 네임스페이스
    statistic           = string  # 통계 유형 (Average, Sum, Minimum, Maximum)
    period              = number  # 평가 기간 (초)
    evaluation_periods  = number  # 평가 기간 수
    threshold           = number  # 임계값
    comparison_operator = string  # 비교 연산자 (GreaterThanThreshold 등)
    alarm_description   = optional(string)      # 알람 설명 (선택사항)
    alarm_actions       = optional(list(string)) # 알림 전송 대상 ARN 리스트 (선택사항)
  }))
  default = []  # 기본값: 빈 리스트 (알람 없음)
}

# ==============================================================================
# 공통 태그 (tags)
# ==============================================================================
# 모든 리소스에 적용될 공통 태그입니다.
#
# 태그 사용 목적:
# - 리소스 관리 및 그룹화
# - 비용 추적 (로그 그룹별 비용 집계)
# - 자동화 정책 적용
#
# 예시:
# tags = {
#   Environment = "production"
#   Project     = "my-web-app"
#   Team        = "backend"
#   ManagedBy   = "Terraform"
#   LogType     = "Application"
# }
# ==============================================================================
variable "tags" {
  description = "공통 태그 맵 (모든 리소스에 적용될 키-값 쌍)"
  type        = map(string)
  default     = {}  # 기본값: 빈 맵 (태그 없음)
}

