# ==============================================================================
# EventBridge 모듈 변수 정의 파일
# ==============================================================================
# 이 파일은 EventBridge 모듈에서 사용할 변수들을 정의합니다.
# EventBridge는 AWS의 서버리스 이벤트 버스 서비스입니다.
# ==============================================================================

# ==============================================================================
# 프로젝트 이름 (project_name)
# ==============================================================================
# 모든 리소스의 이름에 사용되는 기본 프로젝트 이름입니다.
#
# 사용 목적:
# - 규칙 이름 생성
# - 리소스 그룹화 및 관리
# - 비용 추적
#
# 예시:
# - "my-web-app"
# - "event-driven-service"
# ==============================================================================
variable "project_name" {
  description = "프로젝트 이름 (모든 리소스 이름의 접두사로 사용)"
  type        = string
  
  # 필수 변수이므로 default 값이 없습니다
}

# ==============================================================================
# 규칙 이름 (rule_name)
# ==============================================================================
# 생성할 EventBridge 규칙의 이름입니다.
#
# EventBridge 규칙이란?
# - 이벤트를 필터링하고 타겟으로 라우팅하는 규칙
# - 스케줄 기반 또는 이벤트 패턴 기반
# - 타겟(Lambda, SQS, SNS 등)으로 이벤트 전송
#
# 규칙 이름 규칙:
# - 영문자, 숫자, 하이픈(-), 언더스코어(_), 점(.) 사용 가능
# - 최대 64자
# - 의미 있는 이름 사용 권장
#
# 예시:
# - "daily-backup-schedule"
# - "s3-upload-event"
# - "api-error-notification"
#
# 주의사항:
# - 규칙 이름은 변경 가능
# - 같은 리전 내에서 고유해야 함
# ==============================================================================
variable "rule_name" {
  description = "EventBridge 규칙 이름 (예: 'daily-backup-schedule', 's3-upload-event', 이벤트 라우팅 규칙)"
  type        = string
  
  # 필수 변수이므로 default 값이 없습니다
}

# ==============================================================================
# 스케줄 표현식 (schedule_expression)
# ==============================================================================
# 규칙을 실행할 스케줄을 정의하는 표현식입니다 (선택사항).
#
# 스케줄 표현식이란?
# - 규칙을 주기적으로 실행하는 스케줄
# - rate 표현식 또는 cron 표현식 사용
# - 이벤트 패턴과 함께 사용할 수 없음
#
# Rate 표현식:
# - 간단한 주기 실행
# - 형식: rate(값 단위)
# - 예: "rate(5 minutes)" - 5분마다
# - 예: "rate(1 hour)" - 1시간마다
# - 예: "rate(1 day)" - 매일
#
# Cron 표현식:
# - 복잡한 스케줄
# - 형식: cron(분 시 일 월 요일 연도)
# - 예: "cron(0 20 * * ? *)" - 매일 20:00 UTC
# - 예: "cron(0 0 * * ? *)" - 매일 자정
# - 예: "cron(0 0 ? * MON *)" - 매주 월요일 자정
#
# Rate vs Cron:
# - Rate: 간단한 주기 실행 (권장)
# - Cron: 복잡한 스케줄 (시간대, 요일 등)
#
# 사용 사례:
# - 주기적 작업: rate(5 minutes)
# - 일일 백업: rate(1 day) 또는 cron(0 2 * * ? *)
# - 주간 작업: cron(0 0 ? * MON *)
#
# 주의사항:
# - schedule_expression과 event_pattern 중 하나만 사용 가능
# - 둘 다 비어있으면 규칙이 실행되지 않음
# - 최소 간격: 1분
#
# 권장:
# - 간단한 주기: rate 표현식
# - 복잡한 스케줄: cron 표현식
# ==============================================================================
variable "schedule_expression" {
  description = "스케줄 표현식 (선택사항, 예: 'rate(5 minutes)', 'cron(0 20 * * ? *)', 이벤트 패턴과 함께 사용 불가)"
  type        = string
  default     = ""  # 기본값: 빈 문자열 (스케줄 없음)
}

# ==============================================================================
# 이벤트 패턴 (event_pattern)
# ==============================================================================
# 규칙을 트리거할 이벤트를 필터링하는 패턴입니다 (JSON 문자열, 선택사항).
#
# 이벤트 패턴이란?
# - 특정 이벤트만 필터링하여 규칙 실행
# - AWS 서비스 이벤트 또는 커스텀 이벤트
# - 스케줄 표현식과 함께 사용할 수 없음
#
# 이벤트 패턴 형식:
# - JSON 문자열
# - source, detail-type, detail 등으로 필터링
#
# 예시 (S3 버킷 업로드):
# {
#   "source": ["aws.s3"],
#   "detail-type": ["Object Created"],
#   "detail": {
#     "bucket": {
#       "name": ["my-bucket"]
#     }
#   }
# }
#
# 예시 (API Gateway 호출):
# {
#   "source": ["aws.apigateway"],
#   "detail-type": ["API Gateway Stage Execution"],
#   "detail": {
#     "stage": ["production"]
#   }
# }
#
# 주요 이벤트 소스:
# - "aws.s3": S3 이벤트
# - "aws.apigateway": API Gateway 이벤트
# - "aws.lambda": Lambda 이벤트
# - "aws.ec2": EC2 이벤트
# - 커스텀 이벤트: "my.app"
#
# 사용 사례:
# - S3 업로드 시 Lambda 실행
# - API Gateway 호출 시 알림
# - EC2 인스턴스 상태 변경 시 처리
#
# 주의사항:
# - event_pattern과 schedule_expression 중 하나만 사용 가능
# - 둘 다 비어있으면 규칙이 실행되지 않음
# - JSON 형식이 정확해야 함
#
# 권장:
# - 이벤트 기반 작업: event_pattern 사용
# - 주기적 작업: schedule_expression 사용
# ==============================================================================
variable "event_pattern" {
  description = "이벤트 패턴 (선택사항, JSON 문자열, 예: S3 이벤트, 스케줄 표현식과 함께 사용 불가)"
  type        = string
  default     = ""  # 기본값: 빈 문자열 (이벤트 패턴 없음)
}

# ==============================================================================
# 타겟 ARN (target_arn)
# ==============================================================================
# 규칙이 실행될 때 이벤트를 전송할 타겟의 ARN입니다.
#
# 타겟이란?
# - EventBridge 규칙이 이벤트를 전송할 대상
# - Lambda, SQS, SNS, Step Functions 등
#
# 주요 타겟 타입:
# 1. Lambda 함수
#    - ARN: "arn:aws:lambda:region:account-id:function:function-name"
#    - 예: "arn:aws:lambda:ap-northeast-2:123456789012:function:my-function"
#
# 2. SQS 큐
#    - ARN: "arn:aws:sqs:region:account-id:queue-name"
#    - 예: "arn:aws:sqs:ap-northeast-2:123456789012:my-queue"
#
# 3. SNS 토픽
#    - ARN: "arn:aws:sns:region:account-id:topic-name"
#    - 예: "arn:aws:sns:ap-northeast-2:123456789012:my-topic"
#
# 4. Step Functions
#    - ARN: "arn:aws:states:region:account-id:stateMachine:state-machine-name"
#
# 사용 방법:
# - Lambda 모듈의 output 사용
# - 예: target_arn = module.lambda.function_arn
# - 예: target_arn = module.sns.topic_arn
#
# 주의사항:
# - 타겟 ARN은 정확해야 함
# - 타겟에 적절한 권한 필요
# - Lambda 함수는 Invoke 권한 필요
# - SQS 큐는 SendMessage 권한 필요
# ==============================================================================
variable "target_arn" {
  description = "타겟 ARN (예: Lambda 함수, SQS 큐, SNS 토픽 ARN, 이벤트 전송 대상)"
  type        = string
  
  # 필수 변수이므로 default 값이 없습니다
}

# ==============================================================================
# 공통 태그 (tags)
# ==============================================================================
# 모든 리소스에 적용될 공통 태그입니다.
#
# 태그 사용 목적:
# - 리소스 관리 및 그룹화
# - 비용 추적 (규칙별 비용 집계)
# - 자동화 정책 적용
#
# 예시:
# tags = {
#   Environment = "production"
#   Project     = "my-web-app"
#   Team        = "backend"
#   ManagedBy   = "Terraform"
#   RuleType    = "Schedule"
# }
# ==============================================================================
variable "tags" {
  description = "공통 태그 맵 (모든 리소스에 적용될 키-값 쌍)"
  type        = map(string)
  default     = {}  # 기본값: 빈 맵 (태그 없음)
}

