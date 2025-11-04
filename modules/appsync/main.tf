# ==============================================================================
# AppSync 모듈 - GraphQL API 서비스
# ==============================================================================
# AWS AppSync는 GraphQL API를 생성하고 관리하는 서비스입니다.
#
# AppSync 특징:
# - 완전 관리형 GraphQL API
# - 실시간 데이터 동기화 (Subscriptions)
# - 오프라인 지원
# - 자동 캐싱
# - 다양한 데이터 소스 통합
#
# AppSync 데이터 소스:
# - DynamoDB
# - Lambda
# - RDS
# - HTTP
# - Elasticsearch
#
# AppSync 인증:
# - API Key
# - AWS IAM
# - Amazon Cognito User Pools
# - OpenID Connect
#
# AppSync 사용 사례:
# - 모바일 앱 백엔드
# - 실시간 애플리케이션
# - 마이크로서비스 API 게이트웨이
# - 서버리스 GraphQL API
#
# AppSync 비용:
# - 요청당 과금 (100만 요청당 $4)
# - 실시간 업데이트: 연결 시간당 과금
# ==============================================================================

resource "aws_appsync_graphql_api" "main" {
  authentication_type = var.authentication_type
  name                = "${var.project_name}-${var.api_name}"

  schema = var.schema

  # 예시 스키마:
  # schema = <<EOF
  # type Query {
  #   getPost(id: ID!): Post
  # }
  # type Post {
  #   id: ID!
  #   title: String
  # }
  # EOF

  # Cognito User Pool 인증 (선택사항)
  # user_pool_config {
  #   aws_region     = data.aws_region.current.name
  #   user_pool_id   = aws_cognito_user_pool.main.id
  #   default_action = "ALLOW"
  # }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.api_name}"
      Type = "AppSync"
    }
  )
}

resource "aws_appsync_api_key" "main" {
  count      = var.authentication_type == "API_KEY" ? 1 : 0
  api_id     = aws_appsync_graphql_api.main.id
  expires    = "2024-12-31T23:59:59Z"
}

output "api_id" { value = aws_appsync_graphql_api.main.id }
output "api_arn" { value = aws_appsync_graphql_api.main.arn }
output "api_uris" { value = aws_appsync_graphql_api.main.uris }

