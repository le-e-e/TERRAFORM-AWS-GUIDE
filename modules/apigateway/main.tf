# ==============================================================================
# API Gateway 모듈 - REST API 생성
# ==============================================================================
# Amazon API Gateway는 RESTful API를 생성하고 관리하는 서비스입니다.
#
# API Gateway 특징:
# - REST API 생성 및 관리
# - Lambda, HTTP, Mock 등 다양한 백엔드 통합
# - 인증 및 인가 (Cognito, IAM 등)
# - 요청/응답 변환
# - 요청 제한 및 스로틀링
# - API 키 관리
#
# API Gateway 사용 사례:
# - 마이크로서비스 API 게이트웨이
# - 서버리스 API
# - 모바일 앱 백엔드
# - 웹 애플리케이션 API
# ==============================================================================

resource "aws_api_gateway_rest_api" "main" {
  name        = "${var.project_name}-${var.api_name}"
  description = var.api_description != "" ? var.api_description : "API Gateway: ${var.api_name}"

  endpoint_configuration {
    types = [var.endpoint_type]
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.api_name}"
      Type = "APIGateway"
    }
  )
}

# 기본 리소스 (루트)
resource "aws_api_gateway_resource" "proxy" {
  rest_api_id = aws_api_gateway_rest_api.main.id
  parent_id   = aws_api_gateway_rest_api.main.root_resource_id
  path_part   = "{proxy+}"
}

# ANY 메서드
resource "aws_api_gateway_method" "proxy" {
  rest_api_id   = aws_api_gateway_rest_api.main.id
  resource_id   = aws_api_gateway_resource.proxy.id
  http_method   = "ANY"
  authorization = "NONE"
}

# 통합 (Lambda 예시)
# resource "aws_api_gateway_integration" "lambda" {
#   rest_api_id = aws_api_gateway_rest_api.main.id
#   resource_id = aws_api_gateway_resource.proxy.id
#   http_method = aws_api_gateway_method.proxy.http_method
# 
#   integration_http_method = "POST"
#   type                    = "AWS_PROXY"
#   uri                     = aws_lambda_function.main.invoke_arn
# }

# 배포
resource "aws_api_gateway_deployment" "main" {
  rest_api_id = aws_api_gateway_rest_api.main.id

  triggers = {
    redeployment = sha1(jsonencode([
      aws_api_gateway_resource.proxy.id,
      aws_api_gateway_method.proxy.id,
    ]))
  }

  lifecycle {
    create_before_destroy = true
  }
}

# 스테이지
resource "aws_api_gateway_stage" "main" {
  deployment_id = aws_api_gateway_deployment.main.id
  rest_api_id  = aws_api_gateway_rest_api.main.id
  stage_name   = "prod"
}

output "api_id" {
  value = aws_api_gateway_rest_api.main.id
}

output "api_url" {
  value = aws_api_gateway_stage.main.invoke_url
}

