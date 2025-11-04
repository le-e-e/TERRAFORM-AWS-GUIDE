# ==============================================================================
# Lambda 모듈 - 서버리스 함수 생성
# ==============================================================================
# AWS Lambda는 서버리스 컴퓨팅 서비스입니다.
# 
# Lambda 특징:
# - 서버 관리 불필요: AWS가 인프라 관리
# - 사용한 만큼만 비용 지불: 실행 시간과 메모리 사용량 기준
# - 자동 스케일링: 요청이 많아지면 자동으로 확장
# - 이벤트 기반: 다양한 이벤트 소스로 트리거 가능
#
# Lambda 사용 사례:
# - API 백엔드 (API Gateway와 연결)
# - 데이터 처리 (S3 업로드 시 자동 처리)
# - 스케줄 작업 (CloudWatch Events로 주기적 실행)
# - 실시간 파일 변환
# - 웹 애플리케이션 백엔드
#
# Lambda 제한사항:
# - 최대 실행 시간: 15분
# - 메모리: 128MB ~ 10GB
# - 배포 패키지 크기: 50MB (압축), 250MB (압축 해제)
# ==============================================================================

# ==============================================================================
# 1. Lambda 함수 코드 ZIP 파일 생성
# ==============================================================================
# Lambda 함수는 ZIP 파일로 배포됩니다.
# 
# 배포 방법:
# 1. ZIP 파일 업로드 (zip_file_path 사용)
# 2. 인라인 코드 (간단한 함수용, inline_code 사용)
# 3. S3 버킷에서 ZIP 파일 참조
#
# 이 예제에서는 인라인 코드를 사용합니다.
# 실제 프로젝트에서는 ZIP 파일이나 S3를 사용하는 것이 좋습니다.
# ==============================================================================
data "archive_file" "lambda_zip" {
  type        = "zip"
  output_path = "${path.module}/lambda_function.zip"

  source {
    content = var.inline_code != "" ? var.inline_code : <<EOF
# 간단한 Lambda 함수 예제
def lambda_handler(event, context):
    """
    Lambda 함수 핸들러
    
    Args:
        event: Lambda 이벤트 데이터 (dict)
        context: Lambda 컨텍스트 객체
    
    Returns:
        dict: 응답 데이터
    """
    print(f"이벤트 수신: {event}")
    
    # 이벤트에서 데이터 추출
    message = event.get('message', 'Hello from Lambda!')
    
    return {
        'statusCode': 200,
        'body': {
            'message': message,
            'timestamp': context.aws_request_id
        }
    }
EOF
    filename = "lambda_function.py"
  }
}

# ==============================================================================
# 2. Lambda 함수 실행 역할 (IAM 역할)
# ==============================================================================
# Lambda 함수가 실행될 때 필요한 권한을 정의합니다.
#
# IAM 역할 (Role):
# - Lambda 함수가 AWS 서비스에 접근할 때 사용
# - 예: S3 읽기, DynamoDB 쓰기, CloudWatch Logs 쓰기 등
#
# IAM 정책 (Policy):
# - 역할에 부여할 권한 정의
# - 예: "s3:GetObject" 권한으로 S3 객체 읽기
#
# 이 예제에서는 기본 권한만 부여합니다:
# - CloudWatch Logs: 함수 실행 로그 기록
# ==============================================================================
resource "aws_iam_role" "lambda" {
  name = "${var.project_name}-${var.function_name}-role"

  # 신뢰 정책: Lambda 서비스가 이 역할을 가정할 수 있게 함
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"  # Lambda 서비스가 역할 가정
        }
      }
    ]
  })

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.function_name}-role"
      Type = "LambdaRole"
    }
  )
}

# ==============================================================================
# 3. Lambda 함수 기본 실행 정책 (CloudWatch Logs)
# ==============================================================================
# Lambda 함수는 기본적으로 CloudWatch Logs에 로그를 기록합니다.
# 이 정책은 Lambda 함수가 로그를 기록할 수 있게 해줍니다.
# ==============================================================================
resource "aws_iam_role_policy_attachment" "lambda_basic" {
  role       = aws_iam_role.lambda.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
  # AWS 관리형 정책: CloudWatch Logs 쓰기 권한
}

# ==============================================================================
# 4. VPC 내 Lambda 함수용 추가 권한 (선택사항)
# ==============================================================================
# Lambda 함수가 VPC 내 리소스(RDS 등)에 접근해야 할 때 필요합니다.
# VPC 설정이 있으면 이 정책을 추가합니다.
# ==============================================================================
resource "aws_iam_role_policy_attachment" "lambda_vpc" {
  count = var.vpc_config != null ? 1 : 0

  role       = aws_iam_role.lambda.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
  # AWS 관리형 정책: VPC 내 리소스 접근 권한
}

# ==============================================================================
# 5. Lambda 함수 생성
# ==============================================================================
# 실제 Lambda 함수를 생성합니다.
#
# 주요 속성:
# - function_name: 함수 이름 (고유해야 함)
# - runtime: 실행 환경 (Python, Node.js, Java 등)
# - handler: 함수 진입점 (파일명.함수명)
# - role: Lambda 함수 실행 역할 (IAM 역할 ARN)
# - code: 함수 코드 (ZIP 파일)
# - timeout: 최대 실행 시간 (초)
# - memory_size: 할당 메모리 (MB)
# - environment: 환경 변수
# - vpc_config: VPC 설정 (선택사항)
#
# 런타임 예시:
# - python3.11: Python 3.11
# - nodejs18.x: Node.js 18
# - java11: Java 11
# - go1.x: Go 1.x
#
# 핸들러 형식:
# - Python: 파일명.함수명 (예: lambda_function.lambda_handler)
# - Node.js: 파일명.함수명 (예: index.handler)
# - Java: 패키지.클래스::메서드 (예: com.example.Handler::handleRequest)
# ==============================================================================
resource "aws_lambda_function" "main" {
  function_name = "${var.project_name}-${var.function_name}"
  description   = "Lambda 함수: ${var.function_name}"

  # 런타임: 함수 코드가 실행될 환경
  runtime = var.runtime

  # 핸들러: 함수 진입점
  # Python 예: lambda_function.lambda_handler
  handler = var.handler

  # 함수 코드: ZIP 파일 또는 인라인
  filename         = var.zip_file_path != "" ? var.zip_file_path : data.archive_file.lambda_zip.output_path
  source_code_hash = var.zip_file_path != "" ? filebase64sha256(var.zip_file_path) : data.archive_file.lambda_zip.output_base64sha256

  # IAM 역할: Lambda 함수 실행 권한
  role = aws_iam_role.lambda.arn

  # 타임아웃: 최대 실행 시간 (초)
  # 최대 900초 (15분)
  timeout = var.timeout

  # 메모리: 할당 메모리 (MB)
  # 128MB ~ 10,240MB (64MB 단위)
  # 메모리가 많을수록 CPU 성능도 향상
  memory_size = var.memory_size

  # 환경 변수: 함수 코드에서 사용할 변수
  # 예: 데이터베이스 연결 정보, API 키 등
  environment {
    variables = var.environment_variables
  }

  # VPC 설정 (선택사항)
  # VPC 내 리소스(RDS 등)에 접근해야 할 때 설정
  # 주의: VPC 설정 시 콜드 스타트 시간 증가
  dynamic "vpc_config" {
    for_each = var.vpc_config != null ? [var.vpc_config] : []
    content {
      subnet_ids         = vpc_config.value.subnet_ids
      security_group_ids = vpc_config.value.security_group_ids
    }
  }

  # 태그: 리소스 관리
  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.function_name}"
      Type = "Lambda"
    }
  )
}

# ==============================================================================
# 6. Lambda 함수 URL (선택사항)
# ==============================================================================
# Lambda 함수를 HTTP 엔드포인트로 직접 호출할 수 있게 해줍니다.
# API Gateway 없이도 Lambda 함수를 HTTP로 호출 가능합니다.
#
# Lambda Function URL 특징:
# - 간단한 HTTP 엔드포인트
# - API Gateway보다 간단 (비용 절감)
# - CORS 지원
# - 인증/인가 옵션 (NONE 또는 AWS_IAM)
# ==============================================================================
# resource "aws_lambda_function_url" "main" {
#   function_name      = aws_lambda_function.main.function_name
#   authorization_type = "NONE"  # 또는 "AWS_IAM"
# 
#   cors {
#     allow_credentials = false
#     allow_origins     = ["*"]
#     allow_methods     = ["*"]
#     allow_headers     = ["date", "keep-alive"]
#     expose_headers    = ["date", "keep-alive"]
#     max_age           = 86400
#   }
# }

