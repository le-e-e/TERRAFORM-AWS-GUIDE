# ==============================================================================
# 보안 그룹 모듈 - AWS 네트워크 보안 설정
# ==============================================================================
# 보안 그룹(Security Group)은 AWS의 가상 방화벽입니다.
# EC2 인스턴스, RDS 데이터베이스, Lambda 함수 등에 적용하여
# 네트워크 트래픽을 제어합니다.
#
# 주요 특징:
# - 상태 기반(stateful): 아웃바운드 허용 시 자동으로 인바운드 응답 허용
# - 기본적으로 모든 아웃바운드 트래픽 허용
# - 인바운드 트래픽은 명시적으로 허용해야 함
# - 여러 보안 그룹을 하나의 리소스에 적용 가능
#
# 보안 그룹 규칙:
# - type: "ingress" (인바운드) 또는 "egress" (아웃바운드)
# - protocol: "tcp", "udp", "icmp", "all" (-1)
# - from_port / to_port: 포트 범위
# - cidr_blocks: 허용할 IP 주소 범위
# - source_security_group_id: 다른 보안 그룹 참조 (같은 VPC 내)
# ==============================================================================

# ==============================================================================
# 1. 웹 서버용 보안 그룹 (EC2 인스턴스용)
# ==============================================================================
# HTTP/HTTPS 트래픽을 받을 수 있는 웹 서버용 보안 그룹입니다.
#
# 허용하는 트래픽:
# - SSH (포트 22): 서버 관리용 (특정 IP에서만 접근 가능하도록 설정 권장)
# - HTTP (포트 80): 웹 트래픽
# - HTTPS (포트 443): 암호화된 웹 트래픽
#
# 보안 모범 사례:
# - SSH는 특정 IP에서만 접근 가능하도록 제한하는 것이 좋음
# - 프로덕션 환경에서는 0.0.0.0/0 대신 필요한 IP만 허용
# ==============================================================================
resource "aws_security_group" "web_server" {
  name        = "${var.project_name}-web-server-sg"
  description = "웹 서버용 보안 그룹 (HTTP, HTTPS, SSH)"
  vpc_id      = var.vpc_id

  # ============================================================================
  # 인바운드 규칙 (Inbound Rules)
  # ============================================================================
  # 외부에서 리소스로 들어오는 트래픽 규칙
  
  # SSH 접근 (포트 22)
  # 개발 환경에서는 모든 IP 허용, 프로덕션에서는 특정 IP만 허용 권장
  ingress {
    description = "SSH 접근 (서버 관리)"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # ⚠️ 보안: 프로덕션에서는 특정 IP만 허용
  }

  # HTTP 접근 (포트 80)
  ingress {
    description = "HTTP 트래픽"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # 인터넷에서 접근 가능
  }

  # HTTPS 접근 (포트 443)
  ingress {
    description = "HTTPS 트래픽 (암호화된 웹 트래픽)"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # 인터넷에서 접근 가능
  }

  # ============================================================================
  # 아웃바운드 규칙 (Outbound Rules)
  # ============================================================================
  # 리소스에서 외부로 나가는 트래픽 규칙
  # 기본적으로 모든 아웃바운드 허용 (명시적으로 정의 가능)

  egress {
    description = "모든 아웃바운드 트래픽 허용"
    from_port   = 0      # 모든 포트
    to_port     = 0      # 모든 포트
    protocol    = "-1"   # 모든 프로토콜 (tcp, udp, icmp 등)
    cidr_blocks = ["0.0.0.0/0"]  # 모든 IP 주소
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-web-server-sg"
      Type = "WebServer"
    }
  )
}

# ==============================================================================
# 2. 데이터베이스용 보안 그룹 (RDS용)
# ==============================================================================
# 데이터베이스는 보안이 매우 중요하므로 최소한의 접근만 허용합니다.
#
# 허용하는 트래픽:
# - MySQL/PostgreSQL (포트 3306/5432): 웹 서버에서만 접근 가능
#   - source_security_group_id 사용: 웹 서버 보안 그룹만 허용
#
# 보안 강화:
# - 인터넷에서 직접 접근 불가 (0.0.0.0/0 사용 안 함)
# - 웹 서버 보안 그룹에서만 접근 가능
# - 프라이빗 서브넷에 배치 (추가 보안 계층)
# ==============================================================================
resource "aws_security_group" "database" {
  name        = "${var.project_name}-database-sg"
  description = "데이터베이스용 보안 그룹 (MySQL/PostgreSQL)"
  vpc_id      = var.vpc_id

  # MySQL 접근 (포트 3306)
  # 웹 서버 보안 그룹에서만 접근 가능
  ingress {
    description     = "MySQL 접근 (웹 서버에서만)"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.web_server.id]  # 웹 서버 보안 그룹 참조
    # cidr_blocks 대신 security_groups 사용 → 같은 보안 그룹 내 리소스만 접근 가능
  }

  # PostgreSQL 접근 (포트 5432)
  ingress {
    description     = "PostgreSQL 접근 (웹 서버에서만)"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.web_server.id]  # 웹 서버 보안 그룹 참조
  }

  # 아웃바운드: 데이터베이스는 일반적으로 외부로 나가는 트래픽 불필요
  # 하지만 백업이나 업데이트를 위해 제한적으로 허용할 수 있음
  egress {
    description = "모든 아웃바운드 트래픽 허용"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-database-sg"
      Type = "Database"
    }
  )
}

# ==============================================================================
# 3. Lambda 함수용 보안 그룹 (VPC 내 Lambda용)
# ==============================================================================
# Lambda 함수가 VPC 내부의 리소스(RDS 등)에 접근할 때 사용합니다.
#
# Lambda 보안 그룹 특징:
# - VPC 내 Lambda 함수는 보안 그룹을 통해 네트워크 접근 제어
# - 아웃바운드만 주로 사용 (Lambda가 다른 리소스에 접근)
# - 인바운드는 일반적으로 불필요 (Lambda는 이벤트 기반)
# ==============================================================================
resource "aws_security_group" "lambda" {
  name        = "${var.project_name}-lambda-sg"
  description = "Lambda 함수용 보안 그룹 (VPC 내 리소스 접근)"
  vpc_id      = var.vpc_id

  # Lambda는 일반적으로 인바운드 트래픽 불필요
  # (이벤트 기반으로 트리거되므로)

  # 아웃바운드: 데이터베이스 등 VPC 내 리소스 접근
  egress {
    description = "모든 아웃바운드 트래픽 허용 (VPC 내 리소스 접근)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]  # VPC 내 모든 리소스 접근 가능
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-lambda-sg"
      Type = "Lambda"
    }
  )
}

# ==============================================================================
# 4. ALB (Application Load Balancer)용 보안 그룹
# ==============================================================================
# 로드 밸런서는 인터넷에서 들어오는 트래픽을 받아야 하므로
# HTTP/HTTPS 포트를 열어야 합니다.
#
# 로드 밸런서 동작:
# 1. 인터넷에서 HTTP/HTTPS 요청 수신
# 2. 백엔드 EC2 인스턴스로 트래픽 분산
# 3. EC2 인스턴스는 로드 밸런서에서만 트래픽 수신
# ==============================================================================
resource "aws_security_group" "alb" {
  name        = "${var.project_name}-alb-sg"
  description = "Application Load Balancer용 보안 그룹"
  vpc_id      = var.vpc_id

  # HTTP 접근
  ingress {
    description = "HTTP 트래픽"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTPS 접근
  ingress {
    description = "HTTPS 트래픽"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # 아웃바운드: 백엔드 EC2 인스턴스로 트래픽 전달
  egress {
    description = "모든 아웃바운드 트래픽 허용"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-alb-sg"
      Type = "LoadBalancer"
    }
  )
}

