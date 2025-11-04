# ==============================================================================
# Bastion Host 모듈 - 점프 서버
# ==============================================================================
# Bastion Host는 프라이빗 서브넷의 리소스에 접근하기 위한 점프 서버입니다.
#
# Bastion Host 특징:
# - 퍼블릭 서브넷에 배치
# - 프라이빗 서브넷의 리소스에 SSH 접근
# - 보안 강화: SSH 키 페어 필수
# - 특정 IP에서만 접근 가능하도록 설정
#
# Bastion Host 사용 사례:
# - 프라이빗 서브넷의 EC2 인스턴스 접근
# - RDS 데이터베이스 접근
# - 프라이빗 리소스 관리
#
# 보안 모범 사례:
# - 최소 권한 원칙
# - 특정 IP에서만 접근 허용
# - MFA 강제
# - 세션 로깅
# - 자동 패치 적용
# ==============================================================================

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

resource "aws_instance" "bastion" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type
  subnet_id     = var.subnet_id
  key_name      = var.key_name != "" ? var.key_name : null

  vpc_security_group_ids = var.security_group_ids

  # User Data: 보안 강화 설정
  user_data = <<-EOF
    #!/bin/bash
    # 자동 보안 업데이트
    yum update -y
    
    # SSH 보안 강화 (선택사항)
    # sed -i 's/#PermitRootLogin yes/PermitRootLogin no/' /etc/ssh/sshd_config
    # systemctl restart sshd
  EOF

  root_block_device {
    volume_type = "gp3"
    volume_size = 8
    encrypted   = true
    delete_on_termination = true
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-bastion-host"
      Type = "Bastion"
    }
  )
}

# Elastic IP 할당 (고정 IP)
resource "aws_eip" "bastion" {
  domain = "vpc"
  instance = aws_instance.bastion.id

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-bastion-eip"
      Type = "EIP"
    }
  )
}

output "bastion_public_ip" { value = aws_eip.bastion.public_ip }
output "bastion_instance_id" { value = aws_instance.bastion.id }

