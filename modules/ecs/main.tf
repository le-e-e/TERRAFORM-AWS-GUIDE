# ==============================================================================
# ECS 모듈 - 컨테이너 오케스트레이션 서비스
# ==============================================================================
# Amazon ECS (Elastic Container Service)는 컨테이너를 실행하고 관리하는 서비스입니다.
#
# ECS 특징:
# - 완전 관리형: 컨테이너 오케스트레이션 자동 처리
# - Docker 지원: Docker 컨테이너 실행
# - 자동 스케일링: 태스크 수 자동 조정
# - 로드 밸런싱: ALB/NLB와 통합
# - Fargate: 서버리스 컨테이너 실행
#
# ECS 구성 요소:
# - 클러스터: 컨테이너 실행 환경
# - 서비스: 태스크를 관리하고 유지
# - 태스크 정의: 컨테이너 실행 설정
# - 태스크: 실제 실행 중인 컨테이너
#
# ECS 실행 모드:
# - Fargate: 서버리스 (EC2 인스턴스 관리 불필요)
# - EC2: EC2 인스턴스에서 실행 (더 많은 제어)
#
# ECS 사용 사례:
# - 마이크로서비스 아키텍처
# - 웹 애플리케이션
# - 배치 작업
# - CI/CD 파이프라인
# ==============================================================================

# ==============================================================================
# 1. ECS 클러스터 생성
# ==============================================================================
# 클러스터는 ECS 태스크를 실행하는 논리적 그룹입니다.
#
# 클러스터 특징:
# - 여러 서비스를 실행할 수 있는 환경
# - Fargate 또는 EC2에서 실행
# - CloudWatch 컨테이너 인사이트 지원
# ==============================================================================
resource "aws_ecs_cluster" "main" {
  name = "${var.project_name}-${var.cluster_name}"

  # 컨테이너 인사이트 활성화 (선택사항)
  setting {
    name  = "containerInsights"
    value = "enabled"  # CloudWatch 컨테이너 인사이트 활성화
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.cluster_name}"
      Type = "ECSCluster"
    }
  )
}

# ==============================================================================
# 2. ECS 태스크 실행 역할 (Fargate용)
# ==============================================================================
# 태스크가 다른 AWS 서비스에 접근할 때 사용하는 역할입니다.
# ==============================================================================
resource "aws_iam_role" "ecs_task_execution" {
  name = "${var.project_name}-ecs-task-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-ecs-task-execution-role"
      Type = "IAMRole"
    }
  )
}

resource "aws_iam_role_policy_attachment" "ecs_task_execution" {
  role       = aws_iam_role.ecs_task_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# ==============================================================================
# 3. ECS 태스크 역할 (애플리케이션용)
# ==============================================================================
# 애플리케이션이 AWS 서비스에 접근할 때 사용하는 역할입니다.
# ==============================================================================
resource "aws_iam_role" "ecs_task" {
  name = "${var.project_name}-ecs-task-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-ecs-task-role"
      Type = "IAMRole"
    }
  )
}

# ==============================================================================
# 4. ECS 태스크 정의 생성
# ==============================================================================
# 태스크 정의는 컨테이너 실행 설정을 정의합니다.
#
# 주요 설정:
# - 컨테이너 이미지
# - CPU 및 메모리
# - 포트 매핑
# - 환경 변수
# - 로그 설정
# ==============================================================================
resource "aws_ecs_task_definition" "main" {
  family                   = var.task_definition_family
  network_mode             = "awsvpc"  # Fargate는 awsvpc만 지원
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.cpu
  memory                   = var.memory
  execution_role_arn       = aws_iam_role.ecs_task_execution.arn
  task_role_arn            = aws_iam_role.ecs_task.arn

  container_definitions = jsonencode([
    {
      name  = var.container_name
      image = var.container_image

      portMappings = [
        {
          containerPort = var.container_port
          protocol      = "tcp"
        }
      ]

      # 로그 설정
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.ecs.name
          "awslogs-region"        = data.aws_region.current.name
          "awslogs-stream-prefix" = "ecs"
        }
      }

      # 환경 변수 (선택사항)
      # environment = [
      #   {
      #     name  = "ENVIRONMENT"
      #     value = "production"
      #   }
      # ]
    }
  ])

  tags = merge(
    var.tags,
    {
      Name = var.task_definition_family
      Type = "ECSTaskDefinition"
    }
  )
}

# ==============================================================================
# 5. CloudWatch Logs 그룹 생성
# ==============================================================================
# ECS 컨테이너 로그를 저장할 로그 그룹입니다.
# ==============================================================================
resource "aws_cloudwatch_log_group" "ecs" {
  name              = "/ecs/${var.project_name}/${var.service_name}"
  retention_in_days = 7

  tags = merge(
    var.tags,
    {
      Name = "/ecs/${var.project_name}/${var.service_name}"
      Type = "CloudWatchLogs"
    }
  )
}

# ==============================================================================
# 6. ECS 서비스 생성
# ==============================================================================
# 서비스는 태스크를 관리하고 원하는 수를 유지합니다.
#
# 서비스 특징:
# - 태스크 수 자동 유지
# - 로드 밸런서와 통합
# - 자동 스케일링
# - 롤링 업데이트
# ==============================================================================
resource "aws_ecs_service" "main" {
  name            = "${var.project_name}-${var.service_name}"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.main.arn
  desired_count   = var.desired_count
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = var.subnet_ids
    security_groups  = var.security_group_ids
    assign_public_ip = true  # 퍼블릭 서브넷이면 true
  }

  # 로드 밸런서 연결 (선택사항)
  dynamic "load_balancer" {
    for_each = var.target_group_arn != "" ? [1] : []
    content {
      target_group_arn = var.target_group_arn
      container_name   = var.container_name
      container_port   = var.container_port
    }
  }

  # 태스크가 중지되면 자동으로 재시작
  lifecycle {
    ignore_changes = [desired_count]
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.service_name}"
      Type = "ECSService"
    }
  )
}

data "aws_region" "current" {}

