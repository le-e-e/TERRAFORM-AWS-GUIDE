# ==============================================================================
# AppSync 모듈 변수 정의 파일
# ==============================================================================
# 이 파일은 AppSync 모듈에서 사용할 변수들을 정의합니다.
# AppSync는 AWS의 관리형 GraphQL API 서비스입니다.
# ==============================================================================

# ==============================================================================
# 프로젝트 이름 (project_name)
# ==============================================================================
# 모든 리소스의 이름에 사용되는 기본 프로젝트 이름입니다.
#
# 사용 목적:
# - API 이름 생성
# - 리소스 그룹화 및 관리
# - 비용 추적
#
# 예시:
# - "my-web-app"
# - "graphql-api"
# ==============================================================================
variable "project_name" {
  description = "프로젝트 이름 (모든 리소스 이름의 접두사로 사용)"
  type        = string
  
  # 필수 변수이므로 default 값이 없습니다
}

# ==============================================================================
# API 이름 (api_name)
# ==============================================================================
# 생성할 AppSync GraphQL API의 이름입니다.
#
# AppSync란?
# - 관리형 GraphQL API 서비스
# - GraphQL API 생성 및 관리
# - Lambda, DynamoDB, HTTP 등과 통합
# - 실시간 구독 지원
#
# GraphQL API란?
# - REST API의 대안
# - 클라이언트가 필요한 데이터만 요청
# - 단일 엔드포인트로 여러 리소스 접근
# - 타입 안전성 및 스키마 기반
#
# API 이름 규칙:
# - 영문자, 숫자, 하이픈(-), 언더스코어(_) 사용 가능
# - 최대 255자
# - 의미 있는 이름 사용 권장
#
# 예시:
# - "my-graphql-api"
# - "user-service-api"
# - "product-api"
#
# 주의사항:
# - API 이름은 변경 가능
# - 같은 리전 내에서 고유해야 함
# ==============================================================================
variable "api_name" {
  description = "AppSync GraphQL API 이름 (예: 'my-graphql-api', 'user-service-api', GraphQL API 이름)"
  type        = string
  
  # 필수 변수이므로 default 값이 없습니다
}

# ==============================================================================
# GraphQL 스키마 (schema)
# ==============================================================================
# AppSync GraphQL API의 스키마 정의입니다 (GraphQL SDL 형식).
#
# GraphQL 스키마란?
# - API의 데이터 구조와 쿼리/뮤테이션 정의
# - 타입, 필드, 관계 정의
# - GraphQL Schema Definition Language (SDL) 사용
#
# 스키마 구조:
# - type: 데이터 타입 정의
# - Query: 데이터 조회
# - Mutation: 데이터 변경
# - Subscription: 실시간 구독
#
# 기본 스키마 예시:
# type Query {
#   hello: String
# }
#
# 타입 정의 예시:
# type User {
#   id: ID!
#   name: String!
#   email: String!
# }
#
# 쿼리 예시:
# type Query {
#   getUser(id: ID!): User
#   listUsers: [User]
# }
#
# 뮤테이션 예시:
# type Mutation {
#   createUser(name: String!, email: String!): User
#   updateUser(id: ID!, name: String): User
# }
#
# 구독 예시:
# type Subscription {
#   onCreateUser: User
#     @aws_subscribe(mutations: ["createUser"])
# }
#
# 주의사항:
# - 스키마 형식이 정확해야 함
# - GraphQL SDL 구문 준수
# - 스키마는 변경 가능
# - 최대 크기 제한 있음
# ==============================================================================
variable "schema" {
  description = "GraphQL 스키마 정의 (GraphQL SDL 형식, 타입, 쿼리, 뮤테이션 정의, 예: 'type Query { hello: String }')"
  type        = string
  
  # 필수 변수이므로 default 값이 없습니다
}

# ==============================================================================
# 인증 타입 (authentication_type)
# ==============================================================================
# AppSync GraphQL API의 인증 방법입니다.
#
# 인증 타입 옵션:
# 1. "API_KEY" (기본값)
#    - API 키 기반 인증
#    - 간단한 인증
#    - 개발/테스트에 적합
#    - 무료 (제한적)
#
# 2. "AWS_IAM"
#    - AWS IAM 인증
#    - AWS 서비스와 통합
#    - 세밀한 권한 제어
#    - 프로덕션 권장
#
# 3. "AMAZON_COGNITO_USER_POOLS"
#    - Cognito User Pool 인증
#    - 사용자 인증 및 권한
#    - 소셜 로그인 지원
#    - 사용자 기반 API 권장
#
# 4. "OPENID_CONNECT"
#    - OpenID Connect 인증
#    - 외부 인증 제공자 사용
#    - 기업 인증 시스템 통합
#
# 선택 가이드:
# - 개발/테스트: API_KEY (기본값)
# - AWS 서비스 통합: AWS_IAM
# - 사용자 기반: AMAZON_COGNITO_USER_POOLS
# - 엔터프라이즈: OPENID_CONNECT
#
# 권장:
# - 개발 환경: API_KEY (기본값)
# - 프로덕션: AWS_IAM 또는 AMAZON_COGNITO_USER_POOLS
#
# 주의사항:
# - 인증 타입은 생성 후 변경 가능
# - 여러 인증 타입 동시 사용 가능
# - API_KEY는 만료일 설정 가능
# ==============================================================================
variable "authentication_type" {
  description = "인증 타입 (예: 'API_KEY' 개발 기본값, 'AWS_IAM' AWS 서비스, 'AMAZON_COGNITO_USER_POOLS' 사용자 인증)"
  type        = string
  default     = "API_KEY"  # 기본값: API_KEY (개발/테스트 환경)
}

# ==============================================================================
# 공통 태그 (tags)
# ==============================================================================
# 모든 리소스에 적용될 공통 태그입니다.
#
# 태그 사용 목적:
# - 리소스 관리 및 그룹화
# - 비용 추적 (API별 비용 집계)
# - 자동화 정책 적용
#
# 예시:
# tags = {
#   Environment = "production"
#   Project     = "my-web-app"
#   Team        = "backend"
#   ManagedBy   = "Terraform"
#   APIType     = "GraphQL"
# }
# ==============================================================================
variable "tags" {
  description = "공통 태그 맵 (모든 리소스에 적용될 키-값 쌍)"
  type        = map(string)
  default     = {}  # 기본값: 빈 맵 (태그 없음)
}
