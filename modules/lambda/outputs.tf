# ==============================================================================
# Lambda 모듈 출력값 정의
# ==============================================================================

output "function_name" {
  description = "Lambda 함수 이름"
  value       = aws_lambda_function.main.function_name
}

output "function_arn" {
  description = "Lambda 함수 ARN"
  value       = aws_lambda_function.main.arn
}

output "function_invoke_arn" {
  description = "Lambda 함수 호출 ARN (API Gateway에서 사용)"
  value       = aws_lambda_function.main.invoke_arn
}

output "role_arn" {
  description = "Lambda 함수 실행 역할 ARN"
  value       = aws_iam_role.lambda.arn
}

# output "function_url" {
#   description = "Lambda 함수 URL (Lambda Function URL 활성화 시)"
#   value       = aws_lambda_function_url.main.function_url
# }

