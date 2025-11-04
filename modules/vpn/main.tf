# ==============================================================================
# VPN 모듈 - 사이트 간 VPN 연결
# ==============================================================================
# AWS VPN은 VPC와 온프레미스 네트워크를 안전하게 연결합니다.
#
# VPN 특징:
# - IPsec VPN 연결
# - 고가용성 (여러 터널)
# - 자동 장애 복구
# - 온프레미스 네트워크와 VPC 통신
#
# VPN 구성 요소:
# - Virtual Private Gateway: VPC에 연결되는 게이트웨이
# - Customer Gateway: 온프레미스 VPN 장치
# - VPN Connection: 두 게이트웨이 간 연결
#
# VPN 사용 사례:
# - 하이브리드 클라우드
# - 온프레미스 데이터 센터 연결
# - VPC 간 연결
# - 보안 연결
#
# VPN 비용:
# - VPN 연결당 시간당 $0.05
# - 데이터 전송 비용
# ==============================================================================

resource "aws_vpn_gateway" "main" {
  vpc_id = var.vpc_id

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-vpn-gateway"
      Type = "VPNGateway"
    }
  )
}

resource "aws_customer_gateway" "main" {
  bgp_asn    = 65000
  ip_address = var.customer_gateway_ip
  type       = "ipsec.1"

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-customer-gateway"
      Type = "CustomerGateway"
    }
  )
}

resource "aws_vpn_connection" "main" {
  vpn_gateway_id      = aws_vpn_gateway.main.id
  customer_gateway_id = aws_customer_gateway.main.id
  type                = var.vpn_connection_type
  static_routes_only  = length(var.static_routes) > 0

  # 정적 라우트 (선택사항)
  dynamic "static_routes" {
    for_each = var.static_routes
    content {
      destination_cidr_block = static_routes.value
    }
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-vpn-connection"
      Type = "VPNConnection"
    }
  )
}

output "vpn_connection_id" { value = aws_vpn_connection.main.id }
output "vpn_tunnel1_address" { value = aws_vpn_connection.main.tunnel1_address }
output "vpn_tunnel2_address" { value = aws_vpn_connection.main.tunnel2_address }

