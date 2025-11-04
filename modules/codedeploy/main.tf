# ==============================================================================
# CodeDeploy 모듈 - 배포 자동화
# ==============================================================================
# AWS CodeDeploy는 EC2, Lambda, ECS 등에 애플리케이션을 배포합니다.
#
# CodeDeploy 특징:
# - 자동 배포
# - 롤백 지원
# - 블루/그린 배포
# - 무중단 배포
# - 다양한 배포 전략
#
# CodeDeploy 배포 타입:
# - In-Place: 기존 인스턴스에 배포
# - Blue/Green: 새 인스턴스에 배포 후 전환
#
# CodeDeploy 사용 사례:
# - 애플리케이션 배포 자동화
# - 무중단 배포
# - 롤링 업데이트
# - CI/CD 파이프라인
#
# CodeDeploy 비용:
# - 무료 (EC2, 온프레미스)
# - Lambda: 요청당 과금
# ==============================================================================

resource "aws_codedeploy_app" "main" {
  compute_platform = "Server"  # Server, Lambda, ECS
  name             = "${var.project_name}-${var.application_name}"

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.application_name}"
      Type = "CodeDeploy"
    }
  )
}

resource "aws_codedeploy_deployment_group" "main" {
  app_name              = aws_codedeploy_app.main.name
  deployment_group_name = var.deployment_group_name
  service_role_arn      = var.service_role_arn

  # EC2 태그 필터
  dynamic "ec2_tag_filter" {
    for_each = var.ec2_tag_filters
    content {
      key   = ec2_tag_filter.value["key"]
      type  = ec2_tag_filter.value["type"]
      value = ec2_tag_filter.value["value"]
    }
  }

  # 배포 설정
  deployment_config_name = "CodeDeployDefault.AllAtOnce"  # 또는 "CodeDeployDefault.HalfAtATime"

  # 자동 롤백
  auto_rollback_configuration {
    enabled = true
    events  = ["DEPLOYMENT_FAILURE"]
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.deployment_group_name}"
      Type = "CodeDeployGroup"
    }
  )
}

output "application_name" { value = aws_codedeploy_app.main.name }
output "deployment_group_id" { value = aws_codedeploy_deployment_group.main.id }

