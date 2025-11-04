# ==============================================================================
# Transit Gateway 모듈 - 중앙 집중식 네트워크 허브
# ==============================================================================
# AWS Transit Gateway는 여러 VPC와 온프레미스 네트워크를 연결하는 중앙 허브입니다.
#
# Transit Gateway 특징:
# - 여러 VPC를 하나의 게이트웨이로 연결
# - VPN, Direct Connect 통합
# - 라우팅 테이블 관리
# - 멀티캐스트 지원
# - 피어링 지원 (리전 간)
#
# Transit Gateway 사용 사례:
# - 여러 VPC 간 통신
# - 하이브리드 클라우드 (온프레미스 연결)
# - 중앙 집중식 네트워크 관리
# - 네트워크 토폴로지 단순화
#
# Transit Gateway 비용:
# - 시간당 $0.05
# - 데이터 처리: GB당 과금
# ==============================================================================

resource "aws_ec2_transit_gateway" "main" {
  description = "Transit Gateway for ${var.project_name}"
  amazon_side_asn = var.amazon_side_asn

  # 멀티캐스트 지원 (선택사항)
  multicast_support = "disable"

  # DNS 지원 (선택사항)
  dns_support = "enable"

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-tgw"
      Type = "TransitGateway"
    }
  )
}

# VPC 연결 (예시)
# resource "aws_ec2_transit_gateway_vpc_attachment" "main" {
#   subnet_ids         = var.subnet_ids
#   transit_gateway_id = aws_ec2_transit_gateway.main.id
#   vpc_id             = var.vpc_id
# }

output "transit_gateway_id" { value = aws_ec2_transit_gateway.main.id }
output "transit_gateway_arn" { value = aws_ec2_transit_gateway.main.arn }

