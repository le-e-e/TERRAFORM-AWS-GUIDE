# ==============================================================================
# Batch 모듈 - 배치 컴퓨팅 서비스
# ==============================================================================
# AWS Batch는 대규모 배치 컴퓨팅 워크로드를 실행하는 서비스입니다.
#
# Batch 특징:
# - 완전 관리형 배치 처리
# - 자동 스케일링
# - 스팟 인스턴스 활용으로 비용 절감
# - 다양한 컨테이너 이미지 지원
#
# Batch 사용 사례:
# - 과학적 시뮬레이션
# - 데이터 변환 작업
# - 이미지 처리
# - 렌더링 작업
# - 머신러닝 모델 학습
#
# Batch 구성 요소:
# - Compute Environment: 컴퓨팅 리소스 (EC2, Fargate)
# - Job Queue: 작업 대기열
# - Job Definition: 작업 정의
# - Job: 실제 실행되는 작업
#
# Batch 비용:
# - 사용한 EC2/Fargate 리소스에 대해서만 과금
# - 스팟 인스턴스 사용 시 최대 90% 비용 절감
# ==============================================================================

resource "aws_batch_compute_environment" "main" {
  compute_environment_name = "${var.project_name}-${var.compute_environment_name}"
  type                     = "MANAGED"
  state                    = "ENABLED"
  service_role             = aws_iam_role.batch_service.arn

  compute_resources {
    type                = "EC2"
    subnets             = var.subnet_ids
    security_group_ids  = var.security_group_ids
    instance_types      = var.instance_types
    min_vcpus           = var.min_vcpus
    max_vcpus           = var.max_vcpus
    desired_vcpus       = 0
    instance_role       = aws_iam_instance_profile.batch_instance.arn

    # 스팟 인스턴스 사용 (비용 절감)
    bid_percentage = 100  # 100% 스팟 인스턴스 사용
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.compute_environment_name}"
      Type = "Batch"
    }
  )
}

resource "aws_batch_job_queue" "main" {
  name                 = "${var.project_name}-job-queue"
  state                 = "ENABLED"
  priority              = 1
  compute_environments  = [aws_batch_compute_environment.main.arn]

  tags = merge(var.tags, { Name = "${var.project_name}-job-queue", Type = "Batch" })
}

resource "aws_iam_role" "batch_service" {
  name = "${var.project_name}-batch-service-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "batch.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "batch_service" {
  role       = aws_iam_role.batch_service.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBatchServiceRole"
}

resource "aws_iam_instance_profile" "batch_instance" {
  name = "${var.project_name}-batch-instance-profile"
  role = aws_iam_role.batch_instance.name
}

resource "aws_iam_role" "batch_instance" {
  name = "${var.project_name}-batch-instance-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "batch_instance" {
  role       = aws_iam_role.batch_instance.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonEC2ContainerServiceforEC2Role"
}

output "compute_environment_arn" { value = aws_batch_compute_environment.main.arn }
output "job_queue_arn" { value = aws_batch_job_queue.main.arn }

