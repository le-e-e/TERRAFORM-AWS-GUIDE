# ==============================================================================
# Terraform 설정 블록 (terraform {})
# ==============================================================================
# 이 블록은 Terraform 자체의 설정을 정의합니다.
# - required_version: 이 코드를 실행하기 위해 필요한 Terraform 최소 버전
#   ">= 1.0"은 1.0 이상의 버전을 의미합니다
# - required_providers: 이 프로젝트에서 사용할 클라우드 프로바이더를 정의합니다
#   AWS를 사용하므로 "hashicorp/aws" 프로바이더가 필요합니다
#   "~> 5.0"은 5.0 이상이지만 6.0 미만의 버전을 의미합니다 (5.x 버전만 허용)
# ==============================================================================
terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"  # AWS 공식 프로바이더 (Terraform Registry에서 가져옴)
      version = "~> 5.0"         # 버전 제약 조건: 5.0 이상 6.0 미만
    }
    random = {
      source  = "hashicorp/random"  # 랜덤 값 생성용 프로바이더
      version = "~> 3.1"           # 버전 제약 조건: 3.1 이상 4.0 미만
    }
    archive = {
      source  = "hashicorp/archive"  # ZIP 파일 생성용 프로바이더 (Lambda 함수용)
      version = "~> 2.2"             # 버전 제약 조건: 2.2 이상 3.0 미만
    }
  }
}

# ==============================================================================
# AWS 프로바이더 설정 (provider "aws" {})
# ==============================================================================
# 프로바이더는 Terraform과 AWS 클라우드를 연결하는 다리 역할을 합니다.
# - region: AWS 리소스를 생성할 리전 (예: ap-northeast-2 = 서울)
# - access_key: AWS 액세스 키 ID (AWS 자격 증명)
# - secret_key: AWS 시크릿 액세스 키 (AWS 자격 증명)
# 
# ⚠️ 보안 주의사항:
#   실제 프로덕션 환경에서는 변수 대신 환경 변수나 AWS CLI 프로파일을 사용하는 것이 좋습니다.
#   예: AWS_PROFILE=my-profile terraform apply
# ==============================================================================
provider "aws" {
  region     = var.aws_region     # variables.tf에서 정의한 변수 사용
  access_key = var.aws_access_key # AWS 액세스 키 (민감한 정보)
  secret_key = var.aws_secret_key # AWS 시크릿 키 (민감한 정보)
}

# ==============================================================================
# VPC 모듈 호출 (module "vpc" {})
# ==============================================================================
# 모듈은 재사용 가능한 Terraform 코드의 묶음입니다.
# ./modules/vpc 디렉토리에 있는 VPC 모듈을 호출하여 VPC 인프라를 생성합니다.
#
# 모듈 사용의 장점:
# 1. 코드 재사용: 같은 VPC 구조를 여러 프로젝트에서 사용 가능
# 2. 코드 정리: 복잡한 인프라를 작은 단위로 나눠 관리
# 3. 독립성: 모듈은 독립적으로 테스트하고 수정 가능
#
# 모듈에 전달하는 변수들:
# - source: 모듈의 위치 (로컬 경로 "./modules/vpc")
# - project_name: 프로젝트 이름 (리소스 네이밍에 사용)
# - vpc_cidr: VPC의 IP 주소 범위 (예: 10.0.0.0/16)
# - public_subnet_cidrs: 퍼블릭 서브넷의 IP 범위 리스트
# - private_subnet_cidrs: 프라이빗 서브넷의 IP 범위 리스트
# - enable_nat_gateway: NAT 게이트웨이 사용 여부 (비용 관련)
# - tags: 모든 리소스에 공통으로 붙일 태그
# ==============================================================================
module "vpc" {
  source = "./modules/vpc"  # 모듈의 위치 (로컬 파일 시스템 경로)

  # 루트 레벨의 variables.tf에서 정의한 변수들을 모듈에 전달
  project_name         = var.project_name         # 프로젝트 이름
  vpc_cidr             = var.vpc_cidr             # VPC CIDR 블록
  public_subnet_cidrs  = var.public_subnet_cidrs  # 퍼블릭 서브넷 CIDR 리스트
  private_subnet_cidrs = var.private_subnet_cidrs # 프라이빗 서브넷 CIDR 리스트
  enable_nat_gateway   = var.enable_nat_gateway   # NAT 게이트웨이 활성화 여부
  tags                 = var.common_tags          # 공통 태그 맵
}

# ==============================================================================
# 보안 그룹 모듈 호출
# ==============================================================================
# 보안 그룹은 네트워크 방화벽 역할을 합니다.
# EC2, RDS, Lambda 등에 적용하여 네트워크 접근을 제어합니다.
# ==============================================================================
module "security_groups" {
  source = "./modules/security-groups"

  project_name = var.project_name
  vpc_id       = module.vpc.vpc_id  # VPC 모듈에서 생성한 VPC ID 참조
  tags         = var.common_tags
}

# ==============================================================================
# EC2 인스턴스 모듈 호출
# ==============================================================================
# EC2는 가상 서버입니다.
# 웹 서버, 애플리케이션 서버 등에 사용됩니다.
# ==============================================================================
module "ec2" {
  source = "./modules/ec2"

  project_name      = var.project_name
  instance_type     = var.ec2_instance_type
  subnet_id         = module.vpc.public_subnet_ids[0]  # 첫 번째 퍼블릭 서브넷에 배치
  security_group_ids = [module.security_groups.web_server_sg_id]
  key_name          = var.ec2_key_name
  user_data         = var.ec2_user_data
  tags              = var.common_tags
}

# ==============================================================================
# Lambda 함수 모듈 호출
# ==============================================================================
# Lambda는 서버리스 함수입니다.
# 이벤트 기반으로 실행되며 서버 관리가 불필요합니다.
# ==============================================================================
module "lambda" {
  source = "./modules/lambda"

  project_name = var.project_name
  function_name = "hello-world"
  runtime       = "python3.11"
  handler       = "lambda_function.lambda_handler"
  inline_code   = var.lambda_inline_code
  timeout       = 3
  memory_size   = 128
  environment_variables = {
    ENVIRONMENT = "production"
  }
  # VPC 설정: RDS 등 프라이빗 리소스에 접근해야 할 때 활성화
  # vpc_config = {
  #   subnet_ids         = module.vpc.private_subnet_ids
  #   security_group_ids = [module.security_groups.lambda_sg_id]
  # }
  tags = var.common_tags
}

# ==============================================================================
# RDS 데이터베이스 모듈 호출
# ==============================================================================
# RDS는 관리형 관계형 데이터베이스입니다.
# MySQL, PostgreSQL, MariaDB 등을 지원합니다.
# ==============================================================================
module "rds" {
  source = "./modules/rds"

  project_name    = var.project_name
  engine          = var.rds_engine
  engine_version  = var.rds_engine_version
  instance_class  = var.rds_instance_class
  allocated_storage = var.rds_allocated_storage
  db_name         = var.rds_db_name
  db_username     = var.rds_db_username
  db_password     = var.rds_db_password
  subnet_ids      = module.vpc.private_subnet_ids  # 프라이빗 서브넷에 배치 (보안)
  security_group_ids = [module.security_groups.database_sg_id]
  tags            = var.common_tags
}

# ==============================================================================
# S3 버킷 모듈 호출
# ==============================================================================
# S3는 객체 스토리지 서비스입니다.
# 파일, 이미지, 로그 등을 저장하는 데 사용됩니다.
# ==============================================================================
module "s3" {
  source = "./modules/s3"

  project_name      = var.project_name
  bucket_name       = "${var.project_name}-bucket-${random_id.bucket_suffix.hex}"  # 고유한 버킷 이름 생성
  versioning_enabled = var.s3_versioning_enabled
  encryption_enabled = var.s3_encryption_enabled
  public_access_block = var.s3_public_access_block
  tags              = var.common_tags
}

# ==============================================================================
# S3 버킷 고유 이름 생성
# ==============================================================================
# S3 버킷 이름은 전역적으로 고유해야 합니다.
# 랜덤 ID를 추가하여 고유성 보장
# ==============================================================================
resource "random_id" "bucket_suffix" {
  byte_length = 4
}

# ==============================================================================
# IAM 역할 모듈 호출 (EC2용)
# ==============================================================================
# IAM 역할은 EC2 인스턴스가 다른 AWS 서비스에 접근할 수 있게 합니다.
# 예: EC2에서 S3에 접근
# ==============================================================================
module "iam_ec2" {
  source = "./modules/iam"

  project_name = var.project_name
  role_name    = "ec2-s3-access"

  # EC2 서비스가 이 역할을 가정할 수 있게 함
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  # S3 읽기/쓰기 권한 부여
  policy_statements = [
    {
      sid    = "S3Access"
      effect = "Allow"
      actions = [
        "s3:GetObject",
        "s3:PutObject",
        "s3:DeleteObject",
        "s3:ListBucket"
      ]
      resources = [
        "${module.s3.bucket_arn}",
        "${module.s3.bucket_arn}/*"
      ]
    }
  ]

  tags = var.common_tags
}