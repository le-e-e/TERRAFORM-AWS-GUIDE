# ==============================================================================
# VPC Endpoints 모듈 - 프라이빗 AWS 서비스 접근
# ==============================================================================
# VPC Endpoints는 VPC에서 AWS 서비스에 프라이빗으로 접근할 수 있게 합니다.
# 인터넷 게이트웨이, NAT Gateway 없이도 접근 가능
# ==============================================================================

# Gateway Endpoint (S3, DynamoDB만 지원, 무료)
resource "aws_vpc_endpoint" "gateway" {
  for_each = toset([
    for svc in var.service_names : svc
    if svc == "s3" || svc == "dynamodb"
  ])

  vpc_id            = var.vpc_id
  service_name      = "com.amazonaws.${data.aws_region.current.name}.${each.value}"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = data.aws_vpc.main.default_route_table_id

  tags = merge(var.tags, { Name = "${var.project_name}-${each.value}-endpoint", Type = "VPCEndpoint" })
}

# Interface Endpoint (다른 서비스, 유료)
# resource "aws_vpc_endpoint" "interface" {
#   for_each = toset(var.service_names)
#   
#   vpc_id              = var.vpc_id
#   service_name        = "com.amazonaws.${data.aws_region.current.name}.${each.value}"
#   vpc_endpoint_type   = "Interface"
#   subnet_ids          = var.subnet_ids
#   security_group_ids  = [aws_security_group.vpc_endpoint.id]
# }

data "aws_vpc" "main" {
  id = var.vpc_id
}

data "aws_region" "current" {}

