# ==============================================================================
# Terraform 출력값 정의 파일 (outputs.tf)
# ==============================================================================
# 이 파일은 Terraform이 리소스를 생성한 후 출력할 값들을 정의합니다.
# 
# 출력값의 용도:
# 1. terraform apply 후 생성된 리소스 정보 확인
# 2. 다른 Terraform 프로젝트나 모듈에서 참조 (예: EKS 클러스터 생성 시 VPC ID 필요)
# 3. CI/CD 파이프라인에서 다음 단계로 값 전달
# 4. 스크립트나 다른 도구에서 terraform output 명령으로 값 가져오기
#
# 출력값 사용 방법:
# - terraform output: 모든 출력값 표시
# - terraform output vpc_info: 특정 출력값만 표시
# - terraform output -json: JSON 형식으로 출력
# ==============================================================================

# ==============================================================================
# VPC 주요 정보 출력
# ==============================================================================
# VPC 모듈에서 생성된 모든 주요 리소스의 ID와 정보를 한 번에 출력합니다.
# 
# 출력값 구조:
# - vpc_id: 생성된 VPC의 고유 ID (예: vpc-12345678)
# - vpc_cidr: VPC의 IP 주소 범위 (예: 10.0.0.0/16)
# - public_subnets: 퍼블릭 서브넷 ID 리스트 (예: ["subnet-1234", "subnet-5678"])
# - private_subnets: 프라이빗 서브넷 ID 리스트 (예: ["subnet-abcd", "subnet-efgh"])
# - internet_gateway: 인터넷 게이트웨이 ID (예: igw-12345678)
# - nat_gateways: NAT 게이트웨이 ID 리스트 (예: ["nat-1234", "nat-5678"])
#
# 참조 방법:
# - module.vpc.vpc_id: VPC 모듈의 vpc_id 출력값을 참조
# - modules/vpc/outputs.tf 파일에서 정의된 출력값들을 사용
# ==============================================================================
output "vpc_info" {
  description = "VPC 주요 정보 (모든 VPC 관련 리소스 ID를 한 번에 확인)"
  value = {
    vpc_id           = module.vpc.vpc_id              # VPC ID
    vpc_cidr         = module.vpc.vpc_cidr_block      # VPC CIDR 블록
    public_subnets   = module.vpc.public_subnet_ids    # 퍼블릭 서브넷 ID 리스트
    private_subnets  = module.vpc.private_subnet_ids   # 프라이빗 서브넷 ID 리스트
    internet_gateway = module.vpc.internet_gateway_id  # 인터넷 게이트웨이 ID
    nat_gateways     = module.vpc.nat_gateway_ids      # NAT 게이트웨이 ID 리스트
  }
}

# ==============================================================================
# EC2 인스턴스 정보 출력
# ==============================================================================
output "ec2_info" {
  description = "EC2 인스턴스 정보"
  value = {
    instance_id     = module.ec2.instance_id
    public_ip      = module.ec2.instance_public_ip
    private_ip     = module.ec2.instance_private_ip
    instance_arn    = module.ec2.instance_arn
  }
}

# ==============================================================================
# Lambda 함수 정보 출력
# ==============================================================================
output "lambda_info" {
  description = "Lambda 함수 정보"
  value = {
    function_name   = module.lambda.function_name
    function_arn    = module.lambda.function_arn
    invoke_arn      = module.lambda.function_invoke_arn
  }
}

# ==============================================================================
# RDS 데이터베이스 정보 출력
# ==============================================================================
output "rds_info" {
  description = "RDS 데이터베이스 정보 (민감한 정보 제외)"
  value = {
    db_instance_id = module.rds.db_instance_id
    db_endpoint    = module.rds.db_endpoint
    db_address     = module.rds.db_address
    db_port       = module.rds.db_port
    db_name       = module.rds.db_name
    # db_username은 sensitive이므로 출력하지 않음
  }
}

# ==============================================================================
# S3 버킷 정보 출력
# ==============================================================================
output "s3_info" {
  description = "S3 버킷 정보"
  value = {
    bucket_id                = module.s3.bucket_id
    bucket_arn               = module.s3.bucket_arn
    bucket_domain_name       = module.s3.bucket_domain_name
    bucket_regional_domain_name = module.s3.bucket_regional_domain_name
  }
}

# ==============================================================================
# IAM 역할 정보 출력
# ==============================================================================
output "iam_info" {
  description = "IAM 역할 정보"
  value = {
    ec2_role_arn = module.iam_ec2.role_arn
    ec2_role_name = module.iam_ec2.role_name
  }
}

