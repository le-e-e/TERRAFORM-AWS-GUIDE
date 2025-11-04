# ==============================================================================
# Terraform 변수 정의 파일 (variables.tf)
# ==============================================================================
# 이 파일은 Terraform 코드에서 사용할 변수들을 정의합니다.
# 변수는 코드의 재사용성과 유연성을 높여줍니다.
#
# 변수 사용 방법:
# 1. terraform apply 실행 시 입력값을 물어봄
# 2. terraform.tfvars 파일에 변수 값 정의
# 3. terraform apply -var="변수명=값" 형식으로 직접 전달
# 4. 환경 변수로 전달: TF_VAR_변수명=값
#
# 변수 블록 구조:
# - variable "변수명": 변수의 이름 (코드에서 var.변수명으로 참조)
# - description: 변수의 설명 (terraform plan/apply 시 표시됨)
# - type: 변수의 데이터 타입 (string, number, bool, list, map 등)
# - default: 기본값 (생략 가능, 생략하면 필수 변수가 됨)
# ==============================================================================

# ==============================================================================
# 프로젝트 이름 변수
# ==============================================================================
# 모든 AWS 리소스의 이름에 사용되는 프로젝트 식별자입니다.
# 예: "eks-security" → "eks-security-vpc", "eks-security-subnet-1" 등
# ==============================================================================
variable "project_name" {
  description = "프로젝트 이름 (모든 리소스 네이밍에 사용됨)"
  type        = string              # 문자열 타입
  default     = "eks-security"      # 기본값: "eks-security"
}

# ==============================================================================
# VPC CIDR 블록 변수
# ==============================================================================
# VPC(가상 사설 클라우드)의 IP 주소 범위를 정의합니다.
# CIDR 표기법: "10.0.0.0/16"
#   - 10.0.0.0: 네트워크 주소
#   - /16: 서브넷 마스크 (앞 16비트가 네트워크 부분, 65,536개 IP 주소 사용 가능)
# 
# 주의사항:
# - VPC CIDR은 나중에 변경할 수 없으므로 신중하게 선택해야 합니다
# - 다른 VPC나 온프레미스 네트워크와 겹치지 않도록 해야 합니다
# ==============================================================================
variable "vpc_cidr" {
  description = "VPC CIDR 블록 (예: 10.0.0.0/16)"
  type        = string
  default     = "10.0.0.0/16"  # 기본값: 10.0.0.0 ~ 10.0.255.255 범위
}

# ==============================================================================
# 퍼블릭 서브넷 CIDR 리스트 변수
# ==============================================================================
# 인터넷에 직접 접근 가능한 퍼블릭 서브넷들의 IP 범위를 정의합니다.
# list(string): 문자열 리스트 타입
# 
# 예시: ["10.0.1.0/24", "10.0.2.0/24"]
#   - 첫 번째 서브넷: 10.0.1.0 ~ 10.0.1.255 (256개 IP)
#   - 두 번째 서브넷: 10.0.2.0 ~ 10.0.2.255 (256개 IP)
# 
# 일반적으로 여러 가용 영역(AZ)에 퍼블릭 서브넷을 생성하여 고가용성을 확보합니다.
# ==============================================================================
variable "public_subnet_cidrs" {
  description = "Public 서브넷 CIDR 블록 리스트 (인터넷 게이트웨이를 통해 외부 접근 가능)"
  type        = list(string)  # 문자열 리스트 타입
  default     = ["10.0.1.0/24", "10.0.2.0/24"]  # 기본값: 2개의 퍼블릭 서브넷
}

# ==============================================================================
# 프라이빗 서브넷 CIDR 리스트 변수
# ==============================================================================
# 인터넷에 직접 접근할 수 없는 프라이빗 서브넷들의 IP 범위를 정의합니다.
# 프라이빗 서브넷은 보안이 중요한 리소스(데이터베이스, 애플리케이션 서버 등)에 사용됩니다.
# 
# 프라이빗 서브넷의 인터넷 접근:
# - enable_nat_gateway가 true면 NAT 게이트웨이를 통해 아웃바운드만 가능
# - 인바운드는 불가능 (보안 강화)
# ==============================================================================
variable "private_subnet_cidrs" {
  description = "Private 서브넷 CIDR 블록 리스트 (인터넷 직접 접근 불가, NAT Gateway 통해 아웃바운드만 가능)"
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]  # 기본값: 2개의 프라이빗 서브넷
}

# ==============================================================================
# NAT 게이트웨이 활성화 여부 변수
# ==============================================================================
# NAT(Network Address Translation) 게이트웨이는 프라이빗 서브넷의 리소스가
# 인터넷에 접근할 수 있게 해주는 서비스입니다.
# 
# bool 타입: true 또는 false만 가능
# 
# true일 때:
#   - 프라이빗 서브넷의 리소스가 인터넷에 아웃바운드 접근 가능 (업데이트, 패키지 설치 등)
#   - 비용 발생 (시간당 약 $0.045 + 데이터 전송 비용)
# 
# false일 때:
#   - 프라이빗 서브넷의 리소스는 인터넷 접근 불가
#   - 비용 절감
# ==============================================================================
variable "enable_nat_gateway" {
  description = "NAT Gateway 활성화 여부 (프라이빗 서브넷의 인터넷 아웃바운드 접근 허용, 비용 발생)"
  type        = bool  # 불리언 타입 (true/false)
  default     = true  # 기본값: 활성화
}

# ==============================================================================
# 공통 태그 변수
# ==============================================================================
# map(string): 키-값 쌍의 맵 타입 (모든 값이 문자열)
# 
# 태그는 AWS 리소스를 관리하고 비용을 추적하는 데 매우 중요합니다.
# 예: 비용 할당, 리소스 그룹핑, 자동화 스크립트 등에 활용
# 
# 일반적인 태그:
# - Environment: 환경 구분 (dev, staging, production)
# - ManagedBy: 관리 도구 (Terraform, CloudFormation 등)
# - Project: 프로젝트 이름
# - Owner: 담당자
# - CostCenter: 비용 센터
# ==============================================================================
variable "common_tags" {
  description = "공통 태그 (모든 리소스에 자동으로 적용됨)"
  type        = map(string)  # 맵 타입 (키: 문자열, 값: 문자열)
  default = {
    Environment = "production"  # 환경: 프로덕션
    ManagedBy   = "Terraform"  # 관리 도구: Terraform
    Project     = "EKS-Security"  # 프로젝트: EKS 보안
  }
}

# ==============================================================================
# AWS 리전 변수
# ==============================================================================
# AWS 리소스를 생성할 리전(지역)을 지정합니다.
# 
# 주요 AWS 리전:
# - ap-northeast-2: 서울 (한국)
# - ap-northeast-1: 도쿄 (일본)
# - us-east-1: 버지니아 (미국 동부)
# - us-west-2: 오레곤 (미국 서부)
# - eu-west-1: 아일랜드 (유럽)
# 
# 리전 선택 시 고려사항:
# - 사용자와의 거리 (지연 시간)
# - 비용 (리전마다 가격이 다름)
# - 규정 준수 요구사항 (데이터 거주 지역)
# ==============================================================================
variable "aws_region" {
  description = "AWS 리전 (리소스를 생성할 지역)"
  type        = string
  default     = "ap-northeast-2"  # 기본값: 서울 리전
}

# ==============================================================================
# AWS 자격 증명 변수 (추가 필요 시)
# ==============================================================================
# 실제 프로덕션 환경에서는 이 변수들을 사용하지 않고
# AWS CLI 프로파일이나 IAM 역할을 사용하는 것이 더 안전합니다.
# 
# 사용 예시 (terraform.tfvars 파일에 정의):
# aws_access_key = "AKIAIOSFODNN7EXAMPLE"
# aws_secret_key = "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY"
# 
# ⚠️ 보안 주의: terraform.tfvars 파일은 .gitignore에 추가해야 합니다!
# ==============================================================================
variable "aws_access_key" {
  description = "AWS Access Key ID (보안상 변수나 환경 변수로 제공 권장)"
  type        = string
  default     = ""  # 기본값 없음 (필수 입력)
  sensitive   = true  # 민감한 정보로 표시 (출력 시 마스킹됨)
}

variable "aws_secret_key" {
  description = "AWS Secret Access Key (보안상 변수나 환경 변수로 제공 권장)"
  type        = string
  default     = ""  # 기본값 없음 (필수 입력)
  sensitive   = true  # 민감한 정보로 표시 (출력 시 마스킹됨)
}

# ==============================================================================
# EC2 변수
# ==============================================================================
variable "ec2_instance_type" {
  description = "EC2 인스턴스 타입"
  type        = string
  default     = "t3.micro"
}

variable "ec2_key_name" {
  description = "EC2 SSH 키 페어 이름 (선택사항)"
  type        = string
  default     = ""
}

variable "ec2_user_data" {
  description = "EC2 User Data 스크립트 (선택사항)"
  type        = string
  default     = ""
}

# ==============================================================================
# Lambda 변수
# ==============================================================================
variable "lambda_inline_code" {
  description = "Lambda 함수 인라인 코드"
  type        = string
  default     = <<EOF
def lambda_handler(event, context):
    return {
        'statusCode': 200,
        'body': 'Hello from Lambda!'
    }
EOF
}

# ==============================================================================
# RDS 변수
# ==============================================================================
variable "rds_engine" {
  description = "RDS 데이터베이스 엔진"
  type        = string
  default     = "mysql"
}

variable "rds_engine_version" {
  description = "RDS 엔진 버전"
  type        = string
  default     = "8.0"
}

variable "rds_instance_class" {
  description = "RDS 인스턴스 타입"
  type        = string
  default     = "db.t3.micro"
}

variable "rds_allocated_storage" {
  description = "RDS 할당 스토리지 (GB)"
  type        = number
  default     = 20
}

variable "rds_db_name" {
  description = "RDS 데이터베이스 이름"
  type        = string
  default     = "mydb"
}

variable "rds_db_username" {
  description = "RDS 마스터 사용자 이름"
  type        = string
  default     = "admin"
  sensitive   = true
}

variable "rds_db_password" {
  description = "RDS 마스터 비밀번호"
  type        = string
  default     = "ChangeMe123!"  # ⚠️ 실제 환경에서는 반드시 변경!
  sensitive   = true
}

# ==============================================================================
# S3 변수
# ==============================================================================
variable "s3_versioning_enabled" {
  description = "S3 버킷 버전 관리 활성화 여부"
  type        = bool
  default     = false
}

variable "s3_encryption_enabled" {
  description = "S3 버킷 암호화 활성화 여부"
  type        = bool
  default     = true
}

variable "s3_public_access_block" {
  description = "S3 버킷 퍼블릭 액세스 차단 여부"
  type        = bool
  default     = true
}

