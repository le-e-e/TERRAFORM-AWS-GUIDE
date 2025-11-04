# ==============================================================================
# VPC Endpoints 모듈 변수 정의 파일
# ==============================================================================
# 이 파일은 VPC Endpoints 모듈에서 사용할 변수들을 정의합니다.
# VPC Endpoints는 VPC 내에서 AWS 서비스에 프라이빗 연결을 제공하는 서비스입니다.
# ==============================================================================

# ==============================================================================
# 프로젝트 이름 (project_name)
# ==============================================================================
# 모든 리소스의 이름에 사용되는 기본 프로젝트 이름입니다.
#
# 사용 목적:
# - VPC 엔드포인트 이름 생성
# - 리소스 그룹화 및 관리
# - 비용 추적
#
# 예시:
# - "my-web-app"
# - "vpc-endpoints"
# ==============================================================================
variable "project_name" {
  description = "프로젝트 이름 (모든 리소스 이름의 접두사로 사용)"
  type        = string
  
  # 필수 변수이므로 default 값이 없습니다
}

# ==============================================================================
# VPC ID (vpc_id)
# ==============================================================================
# VPC 엔드포인트를 생성할 VPC의 ID입니다.
#
# VPC Endpoints란?
# - VPC 내에서 AWS 서비스에 프라이빗 연결 제공
# - 인터넷 게이트웨이 또는 NAT Gateway 없이 접근
# - 트래픽이 AWS 네트워크 내에서 유지
# - 보안 강화 및 비용 절감
#
# VPC Endpoints 종류:
# 1. Gateway Endpoints (무료)
#    - S3, DynamoDB만 지원
#    - 라우트 테이블에 자동 추가
#    - 무료
#
# 2. Interface Endpoints (유료)
#    - 대부분의 AWS 서비스 지원
#    - ENI(Elastic Network Interface) 사용
#    - 시간당 비용 발생
#
# 사용 방법:
# - VPC 모듈의 output 사용
# - 예: vpc_id = module.vpc.vpc_id
#
# 주의사항:
# - VPC ID는 정확해야 함
# - 존재하지 않는 VPC ID 사용 시 오류
# - VPC와 같은 리전에 있어야 함
# ==============================================================================
variable "vpc_id" {
  description = "VPC ID (VPC 엔드포인트를 생성할 VPC, 예: module.vpc.vpc_id)"
  type        = string
  
  # 필수 변수이므로 default 값이 없습니다
}

# ==============================================================================
# 서브넷 ID 리스트 (subnet_ids)
# ==============================================================================
# VPC 엔드포인트(Interface Endpoints)를 배치할 서브넷들의 ID 리스트입니다.
#
# 서브넷 선택:
# - 여러 가용 영역에 분산 (고가용성)
# - 프라이빗 서브넷 권장 (보안)
# - 최소 2개 서브넷 (다른 가용 영역)
#
# 다중 가용 영역 배포:
# - 엔드포인트를 여러 AZ에 분산
# - 한 AZ 장애 시 다른 AZ에서 계속 작동
# - 고가용성 보장
#
# 주의사항:
# - Gateway Endpoints (S3, DynamoDB): 서브넷 불필요
# - Interface Endpoints: 서브넷 필수
# - 서브넷은 VPC와 같은 리전에 있어야 함
# - 최소 1개 서브넷 필요 (권장: 2개 이상, 다른 가용 영역)
#
# 사용 방법:
# - VPC 모듈의 output 사용
# - 예: subnet_ids = module.vpc.private_subnet_ids
# ==============================================================================
variable "subnet_ids" {
  description = "VPC 엔드포인트를 배치할 서브넷 ID 리스트 (Interface Endpoints용, 프라이빗 서브넷 권장, 예: module.vpc.private_subnet_ids)"
  type        = list(string)  # 리스트 타입: 여러 서브넷 지정 가능
  
  # 필수 변수이므로 default 값이 없습니다
}

# ==============================================================================
# 서비스 이름 리스트 (service_names)
# ==============================================================================
# VPC 엔드포인트를 생성할 AWS 서비스들의 이름 리스트입니다.
#
# 서비스 이름 형식:
# - com.amazonaws.region.service-name
# - 예: "com.amazonaws.ap-northeast-2.s3"
# - 예: "com.amazonaws.ap-northeast-2.dynamodb"
#
# 지원 서비스:
# 1. Gateway Endpoints (무료):
#    - "s3": S3 서비스
#    - "dynamodb": DynamoDB 서비스
#
# 2. Interface Endpoints (유료):
#    - "ec2": EC2 API
#    - "ecs": ECS API
#    - "lambda": Lambda API
#    - "logs": CloudWatch Logs
#    - "sqs": SQS
#    - "sns": SNS
#    - 기타 많은 AWS 서비스
#
# 서비스 이름 확인:
# - AWS 문서에서 확인
# - 예: S3 = "com.amazonaws.region.s3"
# - 예: DynamoDB = "com.amazonaws.region.dynamodb"
#
# 기본값:
# - ["s3", "dynamodb"] (Gateway Endpoints, 무료)
#
# 사용 예시:
# - Gateway Endpoints: ["s3", "dynamodb"]
# - Interface Endpoints: ["ec2", "logs", "sqs"]
# - 혼합: ["s3", "dynamodb", "ec2", "logs"]
#
# 주의사항:
# - 리전별로 서비스 이름 다름
# - Gateway Endpoints는 무료
# - Interface Endpoints는 시간당 비용 발생
# ==============================================================================
variable "service_names" {
  description = "VPC 엔드포인트를 생성할 AWS 서비스 이름 리스트 (예: ['s3', 'dynamodb'] 무료, ['ec2', 'logs'] 유료)"
  type        = list(string)  # 리스트 타입: 여러 서비스 지정 가능
  default     = ["s3", "dynamodb"]  # 기본값: Gateway Endpoints (S3, DynamoDB, 무료)
}

# ==============================================================================
# 공통 태그 (tags)
# ==============================================================================
# 모든 리소스에 적용될 공통 태그입니다.
#
# 태그 사용 목적:
# - 리소스 관리 및 그룹화
# - 비용 추적 (엔드포인트별 비용 집계)
# - 자동화 정책 적용
#
# 예시:
# tags = {
#   Environment = "production"
#   Project     = "my-web-app"
#   Team        = "backend"
#   ManagedBy   = "Terraform"
#   EndpointType = "Gateway"
# }
# ==============================================================================
variable "tags" {
  description = "공통 태그 맵 (모든 리소스에 적용될 키-값 쌍)"
  type        = map(string)
  default     = {}  # 기본값: 빈 맵 (태그 없음)
}
