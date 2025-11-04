output "cluster_id" { value = aws_elasticache_cluster.main.id }
output "cache_endpoint" { value = aws_elasticache_cluster.main.cache_nodes[0].address }
output "cache_port" { value = aws_elasticache_cluster.main.cache_nodes[0].port }

