# ==============================================================================
# Auto Scaling 모듈 - 자동 스케일링 그룹 생성
# ==============================================================================
# Auto Scaling은 트래픽에 따라 EC2 인스턴스를 자동으로 확장/축소합니다.
#
# Auto Scaling 특징:
# - 자동 확장: 트래픽 증가 시 인스턴스 추가
# - 자동 축소: 트래픽 감소 시 인스턴스 제거
# - 고가용성: 여러 가용 영역에 분산 배치
# - 비용 최적화: 필요한 만큼만 인스턴스 실행
#
# Auto Scaling 구성 요소:
# - Launch Template: 인스턴스 생성 템플릿
# - Auto Scaling Group (ASG): 인스턴스 그룹 관리
# - Scaling Policy: 확장/축소 정책
# - CloudWatch Alarms: 메트릭 모니터링
#
# Auto Scaling 사용 사례:
# - 웹 애플리케이션 부하 분산
# - 트래픽 예측 불가능한 애플리케이션
# - 비용 최적화
# - 고가용성 보장
#
# 스케일링 정책:
# - Target Tracking: 목표 지표 유지 (예: CPU 50% 유지)
# - Step Scaling: 단계별 확장/축소
# - Simple Scaling: 단순 확장/축소
# ==============================================================================

# ==============================================================================
# 1. Launch Template 생성
# ==============================================================================
# Launch Template는 EC2 인스턴스를 생성하기 위한 템플릿입니다.
#
# Launch Template 특징:
# - 인스턴스 설정을 템플릿으로 저장
# - 버전 관리 가능
# - Auto Scaling과 함께 사용
# - Spot 인스턴스 지원
#
# 주요 설정:
# - AMI, 인스턴스 타입, 키 페어
# - 보안 그룹, 서브넷
# - User Data 스크립트
# - IAM 역할
# ==============================================================================
resource "aws_launch_template" "main" {
  name_prefix   = "${var.project_name}-${var.launch_template_name}-"
  image_id      = var.ami_id
  instance_type = var.instance_type

  # 키 페어 (선택사항)
  key_name = var.key_name != "" ? var.key_name : null

  # User Data 스크립트
  user_data = var.user_data != "" ? base64encode(var.user_data) : null

  # 네트워크 설정
  vpc_security_group_ids = var.vpc_security_group_ids

  # 태그 지정
  tag_specifications {
    resource_type = "instance"
    tags = merge(
      var.tags,
      {
        Name = "${var.project_name}-${var.launch_template_name}-instance"
        Type = "AutoScaling"
      }
    )
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.launch_template_name}-template"
      Type = "LaunchTemplate"
    }
  )
}

# ==============================================================================
# 2. Auto Scaling Group 생성
# ==============================================================================
# Auto Scaling Group은 인스턴스를 그룹으로 관리하고 자동으로 확장/축소합니다.
#
# 주요 속성:
# - min_size: 최소 인스턴스 수 (항상 유지)
# - max_size: 최대 인스턴스 수 (이 이상 확장 안 됨)
# - desired_capacity: 원하는 인스턴스 수 (시작 시)
# - vpc_zone_identifier: 서브넷 리스트 (여러 AZ에 분산)
# - target_group_arns: ALB 타겟 그룹 연결
# - health_check_type: 헬스 체크 타입
#
# 가용 영역 분산:
# - 여러 AZ에 분산 배치하여 고가용성 보장
# - 하나의 AZ가 장애나도 다른 AZ에서 계속 작동
#
# 헬스 체크:
# - EC2: EC2 인스턴스 상태만 확인
# - ELB: 로드 밸런서 헬스 체크 결과 사용 (권장)
# ==============================================================================
resource "aws_autoscaling_group" "main" {
  name                = "${var.project_name}-${var.launch_template_name}-asg"
  vpc_zone_identifier = var.subnet_ids  # 여러 AZ에 분산
  target_group_arns   = var.target_group_arns
  health_check_type   = var.health_check_type

  # 인스턴스 수 설정
  min_size         = var.min_size
  max_size         = var.max_size
  desired_capacity = var.desired_capacity

  # Launch Template 사용
  launch_template {
    id      = aws_launch_template.main.id
    version = "$Latest"  # 최신 버전 사용
  }

  # 헬스 체크 그레이스 기간 (초)
  # 인스턴스 시작 후 이 시간 동안 헬스 체크 실패해도 제거하지 않음
  health_check_grace_period = 300

  # 인스턴스 보호 (선택사항)
  # protected_from_scale_in = true  # 축소 시 보호

  # Auto Scaling Group 태그
  # tag 블록 형식을 사용해야 합니다 (tags 속성이 아님)
  # propagate_at_launch = true: 인스턴스 시작 시 태그 전파
  tag {
    key                 = "Name"
    value               = "${var.project_name}-${var.launch_template_name}-asg"
    propagate_at_launch = true
  }

  # 공통 태그 추가
  dynamic "tag" {
    for_each = var.tags
    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true  # 인스턴스에도 태그 전파
    }
  }
}

# ==============================================================================
# 3. Auto Scaling 정책 (Target Tracking) 생성
# ==============================================================================
# Target Tracking 정책은 목표 지표를 유지하도록 자동으로 확장/축소합니다.
#
# Target Tracking 특징:
# - 목표 지표 설정 (예: CPU 50%)
# - 자동으로 확장/축소하여 목표 유지
# - 간단하고 효과적
#
# 예시:
# - CPU 사용률 50% 유지
# - 네트워크 인 1000 바이트/초 유지
# ==============================================================================
resource "aws_autoscaling_policy" "target_tracking" {
  name                   = "${var.project_name}-target-tracking-policy"
  autoscaling_group_name = aws_autoscaling_group.main.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"  # CPU 사용률
    }
    target_value = 50.0  # 50% CPU 사용률 유지
  }
}

# ==============================================================================
# 4. CloudWatch 알람 (Step Scaling용) - 선택사항
# ==============================================================================
# CloudWatch 알람은 메트릭을 모니터링하고 임계값을 초과하면 알림을 보냅니다.
#
# Step Scaling:
# - 알람이 트리거되면 단계별로 확장/축소
# - 예: CPU 70% → 1개 추가, CPU 80% → 2개 추가
# ==============================================================================
# resource "aws_cloudwatch_metric_alarm" "cpu_high" {
#   alarm_name          = "${var.project_name}-cpu-high"
#   comparison_operator = "GreaterThanThreshold"
#   evaluation_periods  = 2
#   metric_name         = "CPUUtilization"
#   namespace           = "AWS/EC2"
#   period              = 60
#   statistic           = "Average"
#   threshold           = 70
#   alarm_description   = "CPU 사용률이 70%를 초과했습니다"
# 
#   dimensions = {
#     AutoScalingGroupName = aws_autoscaling_group.main.name
#   }
# 
#   alarm_actions = [aws_autoscaling_policy.scale_up.arn]
# }

