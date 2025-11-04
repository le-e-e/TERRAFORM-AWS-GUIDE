# ==============================================================================
# ElastiCache 모듈 - 인메모리 캐시
# ==============================================================================
# Amazon ElastiCache는 Redis, Memcached를 제공합니다.
# 사용 사례: 캐싱, 세션 스토어, 실시간 분석
# ==============================================================================

resource "aws_elasticache_subnet_group" "main" {
  name       = "${var.project_name}-${var.cluster_id}-subnet"
  subnet_ids = var.subnet_ids
}

resource "aws_elasticache_cluster" "main" {
  cluster_id           = "${var.project_name}-${var.cluster_id}"
  engine               = var.engine
  node_type            = var.node_type
  num_cache_nodes      = var.num_cache_nodes
  parameter_group_name = var.engine == "redis" ? "default.redis7" : "default.memcached1.6"
  subnet_group_name    = aws_elasticache_subnet_group.main.name
  security_group_ids   = var.security_group_ids
  tags                 = merge(var.tags, { Name = "${var.project_name}-${var.cluster_id}", Type = "ElastiCache" })
}

output "cache_endpoint" { value = aws_elasticache_cluster.main.cache_nodes[0].address }

