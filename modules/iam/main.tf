# ==============================================================================
# IAM 모듈 - 권한 관리
# ==============================================================================
# IAM (Identity and Access Management)은 AWS 리소스에 대한 접근을 제어합니다.
#
# IAM 주요 개념:
# - 사용자 (User): AWS를 사용하는 사람 또는 애플리케이션
# - 그룹 (Group): 사용자들의 모음 (권한 관리 편의)
# - 역할 (Role): 임시 권한을 가정할 수 있는 엔티티
# - 정책 (Policy): 권한 정의 문서 (JSON 형식)
#
# IAM 역할 (Role):
# - 임시 자격 증명 제공
# - AWS 서비스 간 권한 위임
# - EC2 인스턴스, Lambda 함수 등에 연결
#
# IAM 정책 (Policy):
# - Effect: Allow 또는 Deny
# - Action: 허용/거부할 작업 (예: s3:GetObject)
# - Resource: 적용 대상 리소스 (ARN)
# - Condition: 조건부 정책 (선택사항)
#
# 보안 모범 사례:
# - 최소 권한 원칙: 필요한 최소한의 권한만 부여
# - 정기적 권한 검토
# - MFA (다중 인증) 활성화
# - 강력한 비밀번호 정책
# ==============================================================================

# ==============================================================================
# 1. IAM 역할 생성
# ==============================================================================
# 역할은 AWS 서비스나 애플리케이션이 임시 자격 증명을 가정할 수 있게 합니다.
#
# 역할 사용 사례:
# - EC2 인스턴스가 S3에 접근
# - Lambda 함수가 DynamoDB에 접근
# - Cross-Account 접근
#
# 신뢰 정책 (Trust Policy):
# - 어떤 서비스가 이 역할을 가정할 수 있는지 정의
# - 예: "ec2.amazonaws.com" → EC2 인스턴스가 역할 가정 가능
# - 예: "lambda.amazonaws.com" → Lambda 함수가 역할 가정 가능
#
# 역할 가정 (Assume Role):
# - 역할을 "임시로 사용"하는 것
# - 임시 자격 증명 (세션 토큰) 발급
# - 보안 강화 (영구 자격 증명 불필요)
# ==============================================================================
resource "aws_iam_role" "main" {
  name = "${var.project_name}-${var.role_name}-role"

  # 신뢰 정책: 어떤 서비스가 이 역할을 가정할 수 있는지 정의
  assume_role_policy = var.assume_role_policy

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.role_name}-role"
      Type = "IAMRole"
    }
  )
}

# ==============================================================================
# 2. 인라인 정책 생성 (선택사항)
# ==============================================================================
# 인라인 정책은 역할에 직접 연결되는 정책입니다.
# 
# 인라인 정책 vs 관리형 정책:
# - 인라인 정책: 역할에 직접 연결, 재사용 불가
# - 관리형 정책: 독립적으로 관리, 여러 역할에 연결 가능
#
# 정책 구조:
# {
#   "Version": "2012-10-17",
#   "Statement": [
#     {
#       "Sid": "StatementId",
#       "Effect": "Allow",
#       "Action": ["s3:GetObject", "s3:PutObject"],
#       "Resource": ["arn:aws:s3:::bucket/*"]
#     }
#   ]
# }
#
# Effect:
# - Allow: 권한 허용
# - Deny: 권한 거부 (Allow보다 우선순위 높음)
#
# Action:
# - 허용/거부할 작업 정의
# - 형식: "서비스:작업" (예: "s3:GetObject", "ec2:DescribeInstances")
# - 와일드카드 사용 가능 (예: "s3:*")
#
# Resource:
# - 적용 대상 리소스 (ARN 형식)
# - 와일드카드 사용 가능 (예: "arn:aws:s3:::bucket/*")
#
# Condition:
# - 조건부 정책 (선택사항)
# - 예: 특정 IP에서만 접근 허용, 특정 시간대만 접근 허용
# ==============================================================================
resource "aws_iam_role_policy" "main" {
  count = length(var.policy_statements) > 0 ? 1 : 0

  name = "${var.project_name}-${var.role_name}-policy"
  role = aws_iam_role.main.id

  # 정책 문서 생성
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      for statement in var.policy_statements : {
        Sid      = statement.sid
        Effect   = statement.effect
        Action   = statement.actions
        Resource = statement.resources
        Condition = length(statement.conditions) > 0 ? {
          for condition in statement.conditions : condition.test => {
            condition.variable = condition.values
          }
        } : null
      }
    ]
  })
}

# ==============================================================================
# 3. AWS 관리형 정책 연결 (선택사항)
# ==============================================================================
# AWS에서 제공하는 관리형 정책을 역할에 연결합니다.
#
# AWS 관리형 정책 예시:
# - AmazonS3ReadOnlyAccess: S3 읽기 전용 접근
# - AmazonS3FullAccess: S3 전체 접근
# - AmazonEC2FullAccess: EC2 전체 접근
# - AWSLambdaBasicExecutionRole: Lambda 기본 실행 권한
# - AmazonRDSFullAccess: RDS 전체 접근
#
# 관리형 정책 사용 시 장점:
# - AWS가 관리하는 최신 권한
# - 검증된 보안 정책
# - 여러 역할에 재사용 가능
#
# 주의사항:
# - 관리형 정책은 너무 광범위한 권한을 줄 수 있음
# - 최소 권한 원칙에 따라 필요한 권한만 포함하는 커스텀 정책 권장
# ==============================================================================
resource "aws_iam_role_policy_attachment" "managed" {
  for_each = toset(var.managed_policy_arns)

  role       = aws_iam_role.main.name
  policy_arn = each.value
}

# ==============================================================================
# 4. IAM 인스턴스 프로파일 (EC2 인스턴스용)
# ==============================================================================
# 인스턴스 프로파일은 EC2 인스턴스가 IAM 역할을 사용할 수 있게 합니다.
#
# 인스턴스 프로파일 필요성:
# - EC2 인스턴스는 직접 IAM 역할을 가질 수 없음
# - 인스턴스 프로파일을 통해 역할을 인스턴스에 연결
# - 인스턴스 내에서 AWS CLI, SDK가 자동으로 역할 자격 증명 사용
#
# 사용 방법:
# - EC2 인스턴스 생성 시 인스턴스 프로파일 지정
# - 인스턴스 내에서 AWS CLI/SDK 사용 시 자동으로 역할 자격 증명 사용
# - 별도의 액세스 키/시크릿 키 불필요
# ==============================================================================
# resource "aws_iam_instance_profile" "main" {
#   name = "${var.project_name}-${var.role_name}-profile"
#   role = aws_iam_role.main.name
# 
#   tags = merge(
#     var.tags,
#     {
#       Name = "${var.project_name}-${var.role_name}-profile"
#       Type = "IAMInstanceProfile"
#     }
#   )
# }

