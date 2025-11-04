# ==============================================================================
# ECR 모듈 - Elastic Container Registry
# ==============================================================================
# Amazon ECR은 Docker 컨테이너 이미지를 저장하는 서비스입니다.
#
# ECR 특징:
# - 완전 관리형 Docker 레지스트리
# - AWS IAM 통합 (접근 제어)
# - 이미지 스캔 (취약점 검사)
# - 이미지 라이프사이클 정책
# - 암호화 지원
#
# ECR 사용 사례:
# - 컨테이너 이미지 저장
# - ECS/EKS 배포
# - CI/CD 파이프라인
# - 이미지 버전 관리
#
# ECR 이미지 태그:
# - MUTABLE: 태그 덮어쓰기 가능
# - IMMUTABLE: 태그 덮어쓰기 불가 (보안 강화)
#
# ECR 비용:
# - 스토리지: GB당 월 $0.10
# - 데이터 전송: 표준 요금
# - 프리티어: 500MB 스토리지 무료
# ==============================================================================

resource "aws_ecr_repository" "main" {
  name                 = "${var.project_name}/${var.repository_name}"
  image_tag_mutability = var.image_tag_mutability

  image_scanning_configuration {
    scan_on_push = var.scan_on_push  # 이미지 푸시 시 자동 스캔
  }

  encryption_configuration {
    encryption_type = "AES256"  # 또는 KMS
  }

  # 이미지 라이프사이클 정책 (선택사항)
  # 오래된 이미지 자동 삭제
  lifecycle_policy {
    policy = jsonencode({
      rules = [{
        rulePriority = 1
        description  = "Keep last 10 images"
        selection = {
          tagStatus     = "any"
          countType      = "imageCountMoreThan"
          countNumber    = 10
        }
        action = {
          type = "expire"
        }
      }]
    })
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}/${var.repository_name}"
      Type = "ECR"
    }
  )
}

output "repository_url" { value = aws_ecr_repository.main.repository_url }
output "repository_arn" { value = aws_ecr_repository.main.arn }

