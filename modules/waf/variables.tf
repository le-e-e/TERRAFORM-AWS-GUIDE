# ==============================================================================
# WAF 모듈 변수 정의 파일
# ==============================================================================
# 이 파일은 WAF (Web Application Firewall) 모듈에서 사용할 변수들을 정의합니다.
# WAF는 웹 애플리케이션을 보호하는 방화벽 서비스입니다.
# ==============================================================================

# ==============================================================================
# 프로젝트 이름 (project_name)
# ==============================================================================
# 모든 리소스의 이름에 사용되는 기본 프로젝트 이름입니다.
#
# 사용 목적:
# - 리소스 이름 생성: "${project_name}-${waf_name}"
# - 리소스 그룹화 및 관리
# - 비용 추적
#
# 예시:
# - "my-web-app"
# - "api-gateway-security"
# ==============================================================================
variable "project_name" {
  description = "프로젝트 이름 (모든 리소스 이름의 접두사로 사용)"
  type        = string
}

# ==============================================================================
# WAF 이름 (waf_name)
# ==============================================================================
# 생성할 WAF Web ACL의 이름입니다.
#
# Web ACL이란?
# - WAF 규칙들을 담는 컨테이너
# - 여러 규칙을 정의하고 우선순위를 설정
# - 실제 보호 기능을 제공하는 리소스
#
# 이름 규칙:
# - 영문자, 숫자, 하이픈(-), 언더스코어(_) 사용 가능
# - 의미 있는 이름 사용 권장
#
# 예시:
# - "main-website-waf"
# - "api-protection"
# - "alb-security"
#
# 최종 리소스 이름:
# - "${project_name}-${waf_name}" 형식으로 생성됨
# - 예: "my-app-main-website-waf"
# ==============================================================================
variable "waf_name" {
  description = "WAF Web ACL 이름 (예: 'main-website-waf', 'api-protection')"
  type        = string
}

# ==============================================================================
# WAF 스코프 (scope)
# ==============================================================================
# WAF를 어디에 적용할지 결정하는 스코프입니다.
#
# 옵션:
# 1. "REGIONAL" (기본값)
#    - Application Load Balancer (ALB)
#    - API Gateway REST API
#    - AppSync GraphQL API
#    - 각 리전에 별도로 생성
#    - 리전별로 다른 규칙 적용 가능
#
# 2. "CLOUDFRONT"
#    - CloudFront 배포
#    - 글로벌 리소스 (모든 리전에서 접근 가능)
#    - 반드시 us-east-1 리전에 생성해야 함!
#    - Edge Location에서 실행 (지연 시간 감소)
#
# 선택 가이드:
# - ALB, API Gateway 사용: "REGIONAL"
# - CloudFront 사용: "CLOUDFRONT"
# - 둘 다 사용: 각각 별도로 생성
#
# 주의사항:
# - CloudFront용 WAF는 반드시 us-east-1 리전에 생성
# - 스코프는 생성 후 변경 불가 (삭제 후 재생성 필요)
# - REGIONAL은 각 리전에서 별도로 생성
#
# 리전 설정:
# - REGIONAL: Terraform이 실행되는 리전에 생성
# - CLOUDFRONT: provider를 us-east-1로 설정해야 함
#   예: provider "aws" { region = "us-east-1" }  # CloudFront용
# ==============================================================================
variable "scope" {
  description = "WAF 스코프 (REGIONAL: ALB/API Gateway용, CLOUDFRONT: CloudFront용 - us-east-1 리전 필요)"
  type        = string
  default     = "REGIONAL"  # 기본값: REGIONAL (가장 일반적)
  
  # validation 예시 (선택사항):
  # validation {
  #   condition     = contains(["REGIONAL", "CLOUDFRONT"], var.scope)
  #   error_message = "스코프는 REGIONAL 또는 CLOUDFRONT여야 합니다."
  # }
}

# ==============================================================================
# 리소스 ARN (resource_arn)
# ==============================================================================
# WAF를 적용할 리소스의 ARN (Amazon Resource Name)입니다.
#
# ARN이란?
# - AWS 리소스를 고유하게 식별하는 주소
# - 형식: arn:aws:서비스:리전:계정ID:리소스타입/리소스ID
#
# 연결 가능한 리소스:
# 1. Application Load Balancer (ALB)
#    형식: arn:aws:elasticloadbalancing:region:account-id:loadbalancer/app/name/id
#    예: module.alb.alb_arn
#
# 2. API Gateway REST API
#    형식: arn:aws:apigateway:region::/restapis/api-id
#    예: module.apigateway.api_arn
#
# 3. CloudFront 배포 (scope가 CLOUDFRONT일 때)
#    형식: arn:aws:cloudfront::account-id:distribution/distribution-id
#    예: module.cloudfront.distribution_arn
#
# 4. AppSync GraphQL API
#    형식: arn:aws:appsync:region:account-id:apis/api-id
#    예: module.appsync.api_arn
#
# 사용 방법:
# - 다른 모듈의 output을 참조
# - 예: resource_arn = module.alb.alb_arn
#
# 주의사항:
# - 스코프와 리소스 타입이 일치해야 함
#   * REGIONAL: ALB, API Gateway, AppSync
#   * CLOUDFRONT: CloudFront
# - 리소스가 먼저 생성되어 있어야 함
# - 각 리소스는 하나의 Web ACL만 연결 가능
# ==============================================================================
variable "resource_arn" {
  description = "WAF를 적용할 리소스의 ARN (예: module.alb.alb_arn, module.apigateway.api_arn)"
  type        = string
  
  # 필수 변수이므로 default 값이 없습니다
  # 모듈을 호출할 때 반드시 값을 전달해야 합니다
}

# ==============================================================================
# 공통 태그 (tags)
# ==============================================================================
# 모든 리소스에 적용될 공통 태그입니다.
#
# 태그 사용 목적:
# - 리소스 관리 및 그룹화
# - 비용 추적
# - 자동화 정책 적용
#
# 예시:
# tags = {
#   Environment = "production"
#   Project     = "my-web-app"
#   ManagedBy   = "Terraform"
#   SecurityLevel = "high"
# }
# ==============================================================================
variable "tags" {
  description = "공통 태그 맵 (모든 리소스에 적용될 키-값 쌍)"
  type        = map(string)
  default     = {}  # 기본값: 빈 맵 (태그 없음)
}

