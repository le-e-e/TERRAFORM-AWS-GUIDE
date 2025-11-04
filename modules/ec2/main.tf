# ==============================================================================
# EC2 모듈 - 가상 서버 생성
# ==============================================================================
# EC2 (Elastic Compute Cloud)는 AWS의 가상 서버 서비스입니다.
# 
# EC2 인스턴스는:
# - 운영체제가 설치된 가상 머신
# - 웹 서버, 애플리케이션 서버, 배치 작업 등에 사용
# - 다양한 인스턴스 타입 제공 (CPU, 메모리, 스토리지 조합)
#
# 주요 구성 요소:
# - AMI (Amazon Machine Image): 운영체제와 소프트웨어가 포함된 이미지
# - 인스턴스 타입: CPU, 메모리, 네트워크 성능 등 하드웨어 사양
# - 키 페어: SSH 접근용 키
# - 보안 그룹: 방화벽 규칙
# - User Data: 인스턴스 시작 시 자동 실행 스크립트
# ==============================================================================

# ==============================================================================
# 1. 최신 Amazon Linux 2 AMI 조회
# ==============================================================================
# AMI (Amazon Machine Image)는 EC2 인스턴스를 생성하기 위한 템플릿입니다.
# 
# 데이터 소스를 사용하여 동적으로 AMI ID를 가져옵니다:
# - 가장 최신 버전의 Amazon Linux 2 사용
# - 하드코딩된 AMI ID 사용 시 AMI 업데이트 시 문제 발생 가능
# - 동적 조회로 항상 최신 AMI 사용
#
# Amazon Linux 2 특징:
# - AWS에서 최적화된 리눅스 배포판
# - yum 패키지 관리자 사용
# - AWS CLI, CloudWatch Agent 등 미리 설치됨
# - 무료 (프리티어 포함)
# ==============================================================================
data "aws_ami" "amazon_linux" {
  most_recent = true  # 가장 최신 AMI 사용
  owners      = ["amazon"]  # Amazon 공식 AMI만 조회

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]  # Amazon Linux 2, x86_64, GP2 스토리지
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]  # Hardware Virtual Machine (가상화 타입)
  }
}

# ==============================================================================
# 2. EC2 인스턴스 생성
# ==============================================================================
# 실제 가상 서버를 생성합니다.
#
# 주요 속성:
# - ami: 사용할 AMI ID (위에서 조회한 AMI)
# - instance_type: 인스턴스 사양 (CPU, 메모리 등)
# - subnet_id: 인스턴스를 배치할 서브넷
# - vpc_security_group_ids: 적용할 보안 그룹들
# - key_name: SSH 접근용 키 페어 (선택사항)
# - user_data: 인스턴스 시작 시 실행할 스크립트
# - associate_public_ip_address: 퍼블릭 IP 자동 할당 여부
#
# 인스턴스 타입 예시:
# - t3.micro: 2 vCPU, 1GB RAM (프리티어)
# - t3.small: 2 vCPU, 2GB RAM
# - t3.medium: 2 vCPU, 4GB RAM
# - t3.large: 2 vCPU, 8GB RAM
#
# 비용:
# - t3.micro는 프리티어에서 월 750시간 무료
# - 인스턴스 타입별로 시간당 비용 다름
# ==============================================================================
resource "aws_instance" "main" {
  # AMI: Amazon Linux 2 최신 버전
  ami = data.aws_ami.amazon_linux.id

  # 인스턴스 타입: CPU, 메모리, 네트워크 성능 결정
  instance_type = var.instance_type

  # 서브넷: 인스턴스를 배치할 네트워크 위치
  subnet_id = var.subnet_id

  # 보안 그룹: 방화벽 규칙 적용
  vpc_security_group_ids = var.security_group_ids

  # SSH 키 페어 (선택사항)
  # 키 페어가 있으면 SSH 접근 가능
  # 없으면 키 없이 접근 불가 (보안 강화)
  key_name = var.key_name != "" ? var.key_name : null

  # User Data: 인스턴스 시작 시 자동 실행 스크립트
  # #!/bin/bash로 시작하는 셸 스크립트
  # 예: 웹 서버 설치, 소프트웨어 다운로드, 설정 파일 작성 등
  user_data = var.user_data != "" ? var.user_data : null

  # 퍼블릭 IP 자동 할당
  # - 퍼블릭 서브넷: true (인터넷 접근 필요)
  # - 프라이빗 서브넷: false (인터넷 접근 불필요)
  # 서브넷의 map_public_ip_on_launch 설정에 따라 자동 결정되지만 명시 가능
  associate_public_ip_address = true

  # 루트 볼륨 설정
  root_block_device {
    volume_type = "gp3"      # 범용 SSD (GP3)
    volume_size = 20         # 20GB (프리티어 최소)
    encrypted   = true      # 암호화 활성화 (보안 강화)
    
    # delete_on_termination: 인스턴스 종료 시 볼륨 삭제 여부
    # true: 인스턴스 종료 시 볼륨도 삭제 (비용 절감)
    # false: 인스턴스 종료 시에도 볼륨 유지 (데이터 보존)
    delete_on_termination = true
  }

  # 태그: 리소스 관리 및 식별
  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-ec2-instance"
      Type = "EC2"
    }
  )
}

# ==============================================================================
# 3. Elastic IP 할당 (선택사항)
# ==============================================================================
# Elastic IP는 고정된 퍼블릭 IP 주소입니다.
#
# Elastic IP vs 자동 할당 퍼블릭 IP:
# - 자동 할당 IP: 인스턴스 중지/시작 시 변경됨
# - Elastic IP: 고정 IP (변경되지 않음)
#
# 사용 사례:
# - DNS 레코드에 IP 주소 하드코딩 시
# - 특정 IP에서만 접근 허용하는 방화벽 규칙 시
#
# 주의사항:
# - 할당만 하고 사용하지 않으면 시간당 비용 발생
# - 인스턴스에 연결되어 사용 중이면 비용 없음
# ==============================================================================
# resource "aws_eip" "ec2" {
#   domain = "vpc"
#   instance = aws_instance.main.id
#   
#   tags = merge(
#     var.tags,
#     {
#       Name = "${var.project_name}-ec2-eip"
#     }
#   )
# }

