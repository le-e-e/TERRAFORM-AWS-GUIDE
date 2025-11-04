# ==============================================================================
# EC2 모듈 출력값 정의
# ==============================================================================

output "instance_id" {
  description = "EC2 인스턴스 ID"
  value       = aws_instance.main.id
}

output "instance_public_ip" {
  description = "EC2 인스턴스 퍼블릭 IP 주소"
  value       = aws_instance.main.public_ip
}

output "instance_private_ip" {
  description = "EC2 인스턴스 프라이빗 IP 주소"
  value       = aws_instance.main.private_ip
}

output "instance_arn" {
  description = "EC2 인스턴스 ARN (Amazon Resource Name)"
  value       = aws_instance.main.arn
}

