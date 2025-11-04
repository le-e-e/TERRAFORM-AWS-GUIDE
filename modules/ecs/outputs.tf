# ==============================================================================
# ECS 모듈 출력값 정의
# ==============================================================================

output "cluster_id" {
  description = "ECS 클러스터 ID"
  value       = aws_ecs_cluster.main.id
}

output "cluster_arn" {
  description = "ECS 클러스터 ARN"
  value       = aws_ecs_cluster.main.arn
}

output "service_id" {
  description = "ECS 서비스 ID"
  value       = aws_ecs_service.main.id
}

output "service_name" {
  description = "ECS 서비스 이름"
  value       = aws_ecs_service.main.name
}

