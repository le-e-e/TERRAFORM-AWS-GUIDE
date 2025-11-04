# ==============================================================================
# IAM 모듈 변수 정의 파일
# ==============================================================================
# 이 파일은 IAM 모듈에서 사용할 변수들을 정의합니다.
# IAM은 AWS의 인증 및 권한 부여 서비스입니다.
# ==============================================================================

# ==============================================================================
# 프로젝트 이름 (project_name)
# ==============================================================================
# 모든 리소스의 이름에 사용되는 기본 프로젝트 이름입니다.
#
# 사용 목적:
# - IAM 역할 이름 생성
# - 리소스 그룹화 및 관리
# - 비용 추적
#
# 예시:
# - "my-web-app"
# - "backend-services"
# ==============================================================================
variable "project_name" {
  description = "프로젝트 이름 (모든 리소스 이름의 접두사로 사용)"
  type        = string
  
  # 필수 변수이므로 default 값이 없습니다
}

# ==============================================================================
# IAM 역할 이름 (role_name)
# ==============================================================================
# 생성할 IAM 역할의 이름입니다.
#
# IAM 역할이란?
# - AWS 리소스나 서비스가 사용할 권한 집합
# - 사용자와 달리 임시 자격 증명 사용
# - EC2, Lambda, ECS 등에서 사용
#
# 역할 이름 규칙:
# - 영문자, 숫자, 하이픈(-), 언더스코어(_), 등호(=), 점(.), @ 사용 가능
# - 최대 64자
# - 의미 있는 이름 사용 권장
#
# 예시:
# - "ec2-role"
# - "lambda-execution-role"
# - "ecs-task-role"
#
# 주의사항:
# - 역할 이름은 변경 불가 (삭제 후 재생성 필요)
# - 같은 계정 내에서 고유해야 함
# ==============================================================================
variable "role_name" {
  description = "IAM 역할 이름 (예: 'ec2-role', 'lambda-execution-role', AWS 리소스가 사용할 권한 집합)"
  type        = string
  
  # 필수 변수이므로 default 값이 없습니다
}

# ==============================================================================
# 역할 가정 정책 (assume_role_policy)
# ==============================================================================
# 역할을 가정할 수 있는 주체(Principal)를 정의하는 정책입니다 (JSON 문자열).
#
# 역할 가정이란?
# - 다른 주체(서비스, 사용자 등)가 역할의 권한을 사용
# - 임시 자격 증명 발급
# - 예: EC2 인스턴스가 역할을 가정하여 S3 접근
#
# Assume Role Policy 구조:
# {
#   "Version": "2012-10-17",
#   "Statement": [
#     {
#       "Effect": "Allow",
#       "Principal": {
#         "Service": "ec2.amazonaws.com"  # EC2 서비스가 역할 가정
#       },
#       "Action": "sts:AssumeRole"
#     }
#   ]
# }
#
# 주요 Principal 타입:
# 1. AWS 서비스
#    - "Service": "ec2.amazonaws.com" (EC2)
#    - "Service": "lambda.amazonaws.com" (Lambda)
#    - "Service": "ecs-tasks.amazonaws.com" (ECS)
#
# 2. AWS 계정
#    - "AWS": "arn:aws:iam::123456789012:root"
#    - 다른 계정의 역할 가정
#
# 3. IAM 사용자/역할
#    - "AWS": "arn:aws:iam::123456789012:user/username"
#    - "AWS": "arn:aws:iam::123456789012:role/rolename"
#
# 예시 (EC2용):
# {
#   "Version": "2012-10-17",
#   "Statement": [
#     {
#       "Effect": "Allow",
#       "Principal": {
#         "Service": "ec2.amazonaws.com"
#       },
#       "Action": "sts:AssumeRole"
#     }
#   ]
# }
#
# 예시 (Lambda용):
# {
#   "Version": "2012-10-17",
#   "Statement": [
#     {
#       "Effect": "Allow",
#       "Principal": {
#         "Service": "lambda.amazonaws.com"
#       },
#       "Action": "sts:AssumeRole"
#     }
#   ]
# }
#
# 주의사항:
# - Principal을 신중하게 설정 (보안)
# - 필요한 서비스만 허용
# - 최소 권한 원칙 적용
#
# 권장:
# - 필요한 서비스만 Principal로 지정
# - 프로덕션에서는 엄격하게 설정
# ==============================================================================
variable "assume_role_policy" {
  description = "역할 가정 정책 (JSON 문자열, 역할을 가정할 수 있는 주체 정의, 예: EC2, Lambda 서비스)"
  type        = string
  
  # 필수 변수이므로 default 값이 없습니다
}

# ==============================================================================
# 인라인 정책 문 (policy_statements)
# ==============================================================================
# 역할에 직접 연결할 인라인 정책의 문(Statement) 리스트입니다 (선택사항).
#
# 인라인 정책이란?
# - 역할에 직접 연결된 정책
# - 역할 삭제 시 함께 삭제됨
# - 역할별로 고유한 권한 정의
#
# 정책 문 구조:
# - sid: Statement ID (선택사항, 식별자)
# - effect: "Allow" 또는 "Deny"
# - actions: 허용할 액션 리스트 (예: ["s3:GetObject", "s3:PutObject"])
# - resources: 적용할 리소스 ARN 리스트
# - conditions: 조건부 정책 (선택사항)
#
# 예시:
# policy_statements = [
#   {
#     sid    = "S3ReadAccess"
#     effect  = "Allow"
#     actions = ["s3:GetObject", "s3:ListBucket"]
#     resources = [
#       "arn:aws:s3:::my-bucket/*",
#       "arn:aws:s3:::my-bucket"
#     ]
#   },
#   {
#     effect  = "Allow"
#     actions = ["logs:CreateLogGroup", "logs:CreateLogStream"]
#     resources = ["*"]
#   }
# ]
#
# 조건부 정책 (conditions):
# - 특정 조건에서만 정책 적용
# - 예: 특정 시간대, 특정 IP에서만 허용
#
# conditions 예시:
# conditions = [
#   {
#     test     = "IpAddress"
#     variable = "aws:SourceIp"
#     values   = ["203.0.113.0/24"]
#   }
# ]
#
# 주의사항:
# - 최소 권한 원칙 적용
# - 필요한 리소스만 허용
# - "*" 리소스 사용 최소화
#
# 권장:
# - 필요한 권한만 부여
# - 리소스를 구체적으로 지정
# - 조건부 정책으로 추가 제한
# ==============================================================================
variable "policy_statements" {
  description = "인라인 정책 문 리스트 (선택사항, 역할에 직접 연결할 권한 정의, 최소 권한 원칙 적용)"
  type = list(object({
    sid       = optional(string)  # Statement ID (선택사항)
    effect    = string            # "Allow" 또는 "Deny"
    actions   = list(string)     # 허용할 액션 리스트
    resources = list(string)     # 적용할 리소스 ARN 리스트
    conditions = optional(list(object({  # 조건부 정책 (선택사항)
      test     = string  # 조건 테스트 (예: "IpAddress")
      variable = string  # 조건 변수 (예: "aws:SourceIp")
      values   = list(string)  # 조건 값 리스트
    })))
  }))
  default = []  # 기본값: 빈 리스트 (인라인 정책 없음)
}

# ==============================================================================
# 관리형 정책 ARN 리스트 (managed_policy_arns)
# ==============================================================================
# 역할에 연결할 AWS 관리형 정책의 ARN 리스트입니다 (선택사항).
#
# 관리형 정책이란?
# - AWS가 미리 정의한 정책
# - 여러 역할에 재사용 가능
# - 자주 사용하는 권한 패턴 제공
#
# AWS 관리형 정책 예시:
# 1. "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
#    - S3 읽기 전용 접근
#
# 2. "arn:aws:iam::aws:policy/AmazonDynamoDBReadOnlyAccess"
#    - DynamoDB 읽기 전용 접근
#
# 3. "arn:aws:iam::aws:policy/CloudWatchLogsFullAccess"
#    - CloudWatch Logs 전체 접근
#
# 4. "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
#    - Lambda 기본 실행 권한 (CloudWatch Logs)
#
# 5. "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
#    - ECS 태스크 실행 권한
#
# 사용 방법:
# - 필요한 AWS 관리형 정책 ARN 지정
# - 여러 정책 동시 사용 가능
#
# 예시:
# managed_policy_arns = [
#   "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess",
#   "arn:aws:iam::aws:policy/CloudWatchLogsFullAccess"
# ]
#
# 주의사항:
# - 관리형 정책은 AWS가 관리 (업데이트 시 자동 반영)
# - 권한이 과도할 수 있음 (최소 권한 원칙 위배 가능)
# - 필요한 경우 인라인 정책으로 세밀하게 제어
#
# 권장:
# - 자주 사용하는 권한: 관리형 정책 사용
# - 세밀한 제어 필요: 인라인 정책 사용
# - 둘 다 사용 가능 (조합)
# ==============================================================================
variable "managed_policy_arns" {
  description = "연결할 AWS 관리형 정책 ARN 리스트 (선택사항, 예: ['arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess'])"
  type        = list(string)  # 리스트 타입: 여러 정책 지정 가능
  default     = []  # 기본값: 빈 리스트 (관리형 정책 없음)
}

# ==============================================================================
# 공통 태그 (tags)
# ==============================================================================
# 모든 리소스에 적용될 공통 태그입니다.
#
# 태그 사용 목적:
# - 리소스 관리 및 그룹화
# - 비용 추적 (역할별 비용 집계)
# - 자동화 정책 적용
#
# 예시:
# tags = {
#   Environment = "production"
#   Project     = "my-web-app"
#   Team        = "backend"
#   ManagedBy   = "Terraform"
#   RoleType    = "EC2-Role"
# }
# ==============================================================================
variable "tags" {
  description = "공통 태그 맵 (모든 리소스에 적용될 키-값 쌍)"
  type        = map(string)
  default     = {}  # 기본값: 빈 맵 (태그 없음)
}

