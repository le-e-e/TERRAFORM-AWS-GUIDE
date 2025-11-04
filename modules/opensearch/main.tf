# ==============================================================================
# OpenSearch 모듈 - 검색 및 분석 엔진
# ==============================================================================
# Amazon OpenSearch는 Elasticsearch 호환 검색 및 분석 엔진입니다.
#
# OpenSearch 특징:
# - Elasticsearch 호환
# - 실시간 검색 및 분석
# - 로그 분석 (ELK 스택)
# - 머신러닝 기능
# - 보안 강화
#
# OpenSearch 사용 사례:
# - 로그 분석 (ELK 스택)
# - 검색 엔진
# - 실시간 분석
# - 애플리케이션 모니터링
# - 데이터 시각화 (Kibana)
#
# OpenSearch 비용:
# - 인스턴스 시간당 비용
# - 스토리지 비용
# ==============================================================================

resource "aws_opensearch_domain" "main" {
  domain_name    = "${var.project_name}-${var.domain_name}"
  engine_version = "OpenSearch_2.3"

  cluster_config {
    instance_type  = var.instance_type
    instance_count = var.instance_count
  }

  ebs_options {
    ebs_enabled = true
    volume_type = "gp3"
    volume_size = var.ebs_volume_size
  }

  vpc_options {
    subnet_ids         = slice(var.subnet_ids, 0, min(2, length(var.subnet_ids)))
    security_group_ids = var.security_group_ids
  }

  # 접근 정책
  access_policies = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = { AWS = "*" }
      Action   = "es:*"
      Resource = "arn:aws:es:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:domain/${var.project_name}-${var.domain_name}/*"
    }]
  })

  # 암호화
  encrypt_at_rest {
    enabled = true
  }

  node_to_node_encryption {
    enabled = true
  }

  domain_endpoint_options {
    enforce_https       = true
    tls_security_policy = "Policy-Min-TLS-1-2-2019-07"
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.domain_name}"
      Type = "OpenSearch"
    }
  )
}

data "aws_region" "current" {}
data "aws_caller_identity" "current" {}

output "domain_id" { value = aws_opensearch_domain.main.domain_id }
output "domain_endpoint" { value = aws_opensearch_domain.main.endpoint }
output "kibana_endpoint" { value = aws_opensearch_domain.main.kibana_endpoint }

