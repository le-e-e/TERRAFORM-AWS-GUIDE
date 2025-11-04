# ==============================================================================
# EKS 모듈 출력값 정의
# ==============================================================================

output "cluster_id" {
  description = "EKS 클러스터 ID"
  value       = aws_eks_cluster.main.id
}

output "cluster_arn" {
  description = "EKS 클러스터 ARN"
  value       = aws_eks_cluster.main.arn
}

output "cluster_endpoint" {
  description = "EKS 클러스터 엔드포인트"
  value       = aws_eks_cluster.main.endpoint
}

output "cluster_security_group_id" {
  description = "EKS 클러스터 보안 그룹 ID"
  value       = aws_eks_cluster.main.vpc_config[0].cluster_security_group_id
}

output "kubeconfig" {
  description = "kubectl 설정 (kubectl 사용 시)"
  value       = "aws eks update-kubeconfig --name ${aws_eks_cluster.main.name} --region ${aws_eks_cluster.main.arn}"
  sensitive   = false
}

