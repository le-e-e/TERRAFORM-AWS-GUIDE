# ==============================================================================
# Step Functions 모듈 - 서버리스 워크플로우
# ==============================================================================
# AWS Step Functions는 분산 애플리케이션의 워크플로우를 시각화하고 조정합니다.
#
# Step Functions 특징:
# - 서버리스 워크플로우 오케스트레이션
# - 시각적 워크플로우 정의
# - 에러 처리 및 재시도 자동화
# - 여러 AWS 서비스 통합
#
# Step Functions 사용 사례:
# - 데이터 처리 파이프라인
# - 마이크로서비스 오케스트레이션
# - ETL 작업
# - 승인 워크플로우
# - 배치 작업 스케줄링
#
# State Machine 타입:
# - Standard: 짧은 실행 시간, 높은 처리량
# - Express: 긴 실행 시간, 낮은 처리량
#
# Step Functions 비용:
# - 상태 전환당 과금
# - 프리티어: 월 4,000 상태 전환 무료
# ==============================================================================

resource "aws_sfn_state_machine" "main" {
  name     = "${var.project_name}-${var.state_machine_name}"
  role_arn = aws_iam_role.stepfunctions.arn

  definition = var.definition

  # 예시 정의:
  # {
  #   "Comment": "Hello World example",
  #   "StartAt": "HelloWorld",
  #   "States": {
  #     "HelloWorld": {
  #       "Type": "Task",
  #       "Resource": "arn:aws:lambda:region:account:function:hello-world",
  #       "End": true
  #     }
  #   }
  # }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.state_machine_name}"
      Type = "StepFunctions"
    }
  )
}

resource "aws_iam_role" "stepfunctions" {
  name = "${var.project_name}-stepfunctions-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "states.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy" "stepfunctions" {
  role = aws_iam_role.stepfunctions.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "lambda:InvokeFunction"
      ]
      Resource = "*"
    }]
  })
}

output "state_machine_arn" { value = aws_sfn_state_machine.main.arn }
output "state_machine_name" { value = aws_sfn_state_machine.main.name }

