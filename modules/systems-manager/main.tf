# ==============================================================================
# Systems Manager 모듈 - 인프라 관리 및 자동화
# ==============================================================================
# AWS Systems Manager는 AWS 리소스를 관리하고 자동화하는 서비스입니다.
#
# Systems Manager 주요 기능:
# - Parameter Store: 설정 데이터 저장 (이미 별도 모듈로 구현)
# - Session Manager: SSH 없이 EC2 접근
# - Patch Manager: 패치 자동 관리
# - Run Command: 원격 명령 실행
# - State Manager: 상태 관리
# - Automation: 자동화 작업
#
# Systems Manager 사용 사례:
# - SSH 없이 EC2 접근
# - 패치 자동 관리
# - 인벤토리 수집
# - 자동화 작업 실행
# - 설정 관리
#
# Systems Manager 비용:
# - 대부분 기능 무료
# - Automation: 작업당 과금
# ==============================================================================

resource "aws_ssm_document" "main" {
  name          = "${var.project_name}-${var.document_name}"
  document_type = var.document_type
  document_format = "JSON"

  content = var.document_content

  # 예시 문서 내용:
  # {
  #   "schemaVersion": "2.2",
  #   "description": "Example command document",
  #   "mainSteps": [
  #     {
  #       "action": "aws:runShellScript",
  #       "name": "example",
  #       "inputs": {
  #         "runCommand": ["echo 'Hello World'"]
  #       }
  #     }
  #   ]
  # }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.document_name}"
      Type = "SSM-Document"
    }
  )
}

# ==============================================================================
# Session Manager 설정 (SSH 없이 EC2 접근)
# ==============================================================================
# Session Manager는 SSH 키 없이 EC2 인스턴스에 접근할 수 있게 해줍니다.
#
# Session Manager 특징:
# - SSH 키 불필요
# - 모든 세션 로깅
# - IAM 기반 접근 제어
# - 포트 포워딩 지원
# ==============================================================================
# EC2 인스턴스에 SSM Agent 설치 필요 (Amazon Linux 2는 기본 포함)
# IAM 역할에 AmazonSSMManagedInstanceCore 정책 필요

output "document_arn" { value = aws_ssm_document.main.arn }

