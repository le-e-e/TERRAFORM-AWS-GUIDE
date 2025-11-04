# ==============================================================================
# ALB 모듈 - Application Load Balancer 생성
# ==============================================================================
# Application Load Balancer (ALB)는 7계층(애플리케이션 계층) 로드 밸런서입니다.
#
# ALB 특징:
# - 7계층 로드 밸런싱: HTTP/HTTPS 트래픽 처리
# - 경로 기반 라우팅: URL 경로에 따라 다른 타겟 그룹으로 라우팅
# - 호스트 기반 라우팅: 도메인에 따라 다른 타겟 그룹으로 라우팅
# - 컨테이너 지원: ECS, EKS와 통합
# - WebSocket 지원
# - SSL/TLS 종료
#
# ALB vs NLB vs CLB:
# - ALB: 애플리케이션 계층, HTTP/HTTPS, 가장 유연함
# - NLB: 네트워크 계층, TCP/UDP, 높은 성능
# - CLB: 클래식 로드 밸런서 (레거시, 권장 안 함)
#
# ALB 구성 요소:
# - 리스너 (Listener): 포트와 프로토콜 정의
# - 리스너 규칙 (Listener Rule): 트래픽 라우팅 규칙
# - 타겟 그룹 (Target Group): 백엔드 서버 그룹
# - 타겟 (Target): 실제 서버 (EC2 인스턴스 등)
#
# ALB 사용 사례:
# - 웹 애플리케이션 부하 분산
# - 마이크로서비스 라우팅
# - 컨테이너 오케스트레이션 (ECS, EKS)
# - A/B 테스팅
# ==============================================================================

# ==============================================================================
# 1. ALB 생성
# ==============================================================================
# Application Load Balancer는 여러 가용 영역에 걸쳐 트래픽을 분산합니다.
#
# 주요 속성:
# - name: ALB 이름
# - load_balancer_type: "application" (ALB)
# - subnets: 최소 2개의 서브넷 (다른 가용 영역)
# - security_groups: 보안 그룹
# - internal: 내부/외부 ALB 여부
# - enable_deletion_protection: 삭제 보호
#
# 서브넷 요구사항:
# - 최소 2개의 서브넷 (다른 가용 영역)
# - 퍼블릭 서브넷 (인터넷 연결 ALB) 또는 프라이빗 서브넷 (내부 ALB)
#
# 보안 그룹:
# - 인바운드: HTTP (80), HTTPS (443) 허용
# - 아웃바운드: 백엔드 타겟으로 트래픽 전송
# ==============================================================================
resource "aws_lb" "main" {
  name               = "${var.project_name}-${var.alb_name}"
  load_balancer_type = "application"
  internal           = var.internal
  security_groups    = var.security_group_ids
  subnets            = var.subnet_ids

  # 삭제 보호 (프로덕션 환경에서는 true 권장)
  enable_deletion_protection = var.enable_deletion_protection

  # HTTP/2 활성화 (성능 향상)
  enable_http2 = var.enable_http2

  # 연결 유휴 타임아웃 (초)
  idle_timeout = var.idle_timeout

  # 액세스 로그 (선택사항)
  # access_logs {
  #   bucket  = "my-alb-logs"
  #   enabled = true
  # }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.alb_name}"
      Type = "ALB"
    }
  )
}

# ==============================================================================
# 2. ALB 타겟 그룹 생성
# ==============================================================================
# 타겟 그룹은 백엔드 서버들을 그룹화합니다.
#
# 타겟 그룹 특징:
# - 여러 타겟(EC2 인스턴스 등)을 그룹으로 관리
# - 헬스 체크 설정
# - 트래픽 분산 알고리즘 선택
#
# 헬스 체크:
# - 정기적으로 타겟의 상태 확인
# - 비정상 타겟은 트래픽에서 제외
# - 정상 상태가 되면 다시 트래픽 라우팅
#
# 프로토콜 및 포트:
# - HTTP 또는 HTTPS
# - 타겟 포트 지정
# ==============================================================================
resource "aws_lb_target_group" "main" {
  name     = "${var.project_name}-${var.alb_name}-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = data.aws_subnet.main[0].vpc_id  # 서브넷에서 VPC ID 가져오기

  # 헬스 체크 설정
  health_check {
    enabled             = true
    healthy_threshold   = 2   # 연속 성공 횟수
    unhealthy_threshold = 2   # 연속 실패 횟수
    timeout             = 5   # 타임아웃 (초)
    interval            = 30  # 체크 간격 (초)
    path                = "/" # 헬스 체크 경로
    protocol            = "HTTP"
    matcher             = "200" # 성공 응답 코드
  }

  # 스티키 세션 (선택사항)
  # 같은 사용자의 요청을 같은 타겟으로 라우팅
  # stickiness {
  #   enabled = true
  #   type    = "lb_cookie"
  #   cookie_duration = 86400  # 쿠키 유지 시간 (초)
  # }

  # 연결 드레이닝 (Draining)
  # 타겟을 제거할 때 기존 연결 유지
  deregistration_delay = 30

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.alb_name}-tg"
      Type = "TargetGroup"
    }
  )
}

# ==============================================================================
# 3. ALB 리스너 생성 (HTTP)
# ==============================================================================
# 리스너는 지정된 포트에서 연결 요청을 수신합니다.
#
# 리스너 규칙:
# - 기본 규칙: 모든 요청을 기본 타겟 그룹으로 라우팅
# - 조건부 규칙: 경로, 호스트, 헤더 등에 따라 다른 타겟 그룹으로 라우팅
#
# HTTP 리스너:
# - 포트 80에서 HTTP 트래픽 수신
# - HTTPS로 리다이렉트하는 것이 권장
# ==============================================================================
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port              = "80"
  protocol          = "HTTP"

  # 기본 액션: 모든 요청을 타겟 그룹으로 전달
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.main.arn
  }

  # HTTPS로 리다이렉트 (권장)
  # default_action {
  #   type = "redirect"
  #   redirect {
  #     port        = "443"
  #     protocol    = "HTTPS"
  #     status_code = "HTTP_301"
  #   }
  # }
}

# ==============================================================================
# 4. ALB 리스너 생성 (HTTPS) - 선택사항
# ==============================================================================
# HTTPS 리스너는 SSL/TLS 암호화된 트래픽을 처리합니다.
#
# SSL 인증서:
# - ACM (AWS Certificate Manager)에서 발급받은 인증서 사용
# - 도메인 검증 필요
# - 무료 (AWS 관리)
#
# SSL/TLS 종료:
# - ALB에서 SSL/TLS 암호화/복호화 처리
# - 백엔드로는 HTTP로 전송 가능 (보안 그룹으로 보호)
# ==============================================================================
# resource "aws_lb_listener" "https" {
#   load_balancer_arn = aws_lb.main.arn
#   port              = "443"
#   protocol          = "HTTPS"
#   ssl_policy        = "ELBSecurityPolicy-TLS-1-2-2017-01"  # SSL 정책
#   certificate_arn   = "arn:aws:acm:region:account:certificate/cert-id"  # ACM 인증서 ARN
# 
#   default_action {
#     type             = "forward"
#     target_group_arn = aws_lb_target_group.main.arn
#   }
# }

# ==============================================================================
# 5. 서브넷 데이터 소스 (VPC ID 가져오기용)
# ==============================================================================
data "aws_subnet" "main" {
  count = length(var.subnet_ids)
  id    = var.subnet_ids[count.index]
}

