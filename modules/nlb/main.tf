# ==============================================================================
# NLB 모듈 - Network Load Balancer
# ==============================================================================
# Network Load Balancer는 4계층(네트워크 계층) 로드 밸런서입니다.
#
# NLB vs ALB:
# - NLB: TCP/UDP 트래픽, 높은 성능, 낮은 지연 시간
# - ALB: HTTP/HTTPS 트래픽, 7계층 기능, 경로 기반 라우팅
#
# NLB 특징:
# - 초당 수백만 개의 요청 처리
# - 초 단위 자동 스케일링
# - 고정 IP 주소 (Elastic IP)
# - 프리젠테이션 레이어 없음 (패킷 레벨)
#
# NLB 사용 사례:
# - 고성능이 필요한 애플리케이션
# - TCP/UDP 트래픽 로드 밸런싱
# - 게임 서버
# - IoT 데이터 수집
#
# NLB 비용:
# - 시간당 $0.0225
# - LCU (Load Balancer Capacity Unit) 당 과금
# ==============================================================================

resource "aws_lb" "main" {
  name               = "${var.project_name}-${var.nlb_name}"
  load_balancer_type = "network"
  internal           = var.internal
  subnets            = var.subnet_ids

  enable_deletion_protection = false

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.nlb_name}"
      Type = "NLB"
    }
  )
}

resource "aws_lb_target_group" "main" {
  name     = "${var.project_name}-${var.nlb_name}-tg"
  port     = 80
  protocol = "TCP"
  vpc_id   = data.aws_subnet.main[0].vpc_id

  health_check {
    protocol = "TCP"
    port     = "traffic-port"
  }

  tags = merge(var.tags, { Name = "${var.project_name}-${var.nlb_name}-tg", Type = "TargetGroup" })
}

resource "aws_lb_listener" "main" {
  load_balancer_arn = aws_lb.main.arn
  port              = "80"
  protocol          = "TCP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.main.arn
  }
}

data "aws_subnet" "main" {
  count = length(var.subnet_ids)
  id    = var.subnet_ids[count.index]
}

output "nlb_arn" { value = aws_lb.main.arn }
output "nlb_dns_name" { value = aws_lb.main.dns_name }

