# ==============================================================================
# Transfer Family 모듈 - 파일 전송 서비스
# ==============================================================================
# AWS Transfer Family는 SFTP, FTPS, FTP를 사용한 파일 전송 서비스입니다.
#
# Transfer Family 특징:
# - 완전 관리형 파일 전송
# - SFTP, FTPS, FTP 지원
# - S3와 통합
# - IAM 기반 인증
# - 자동 스케일링
#
# Transfer Family 사용 사례:
# - 파일 공유
# - 데이터 전송
# - 백업 수집
# - 파트너와의 파일 교환
#
# Transfer Family 프로토콜:
# - SFTP: Secure File Transfer Protocol
# - FTPS: FTP over SSL/TLS
# - FTP: File Transfer Protocol
#
# Transfer Family 비용:
# - 시간당 $0.30
# - 데이터 전송: GB당 과금
# ==============================================================================

resource "aws_transfer_server" "main" {
  identity_provider_type = var.identity_provider_type
  protocols              = var.protocols
  endpoint_type          = var.endpoint_type

  # VPC 엔드포인트 (선택사항)
  # endpoint_type = "VPC"
  # subnet_ids    = var.subnet_ids
  # security_group_ids = var.security_group_ids

  # 로그 설정
  logging_role = aws_iam_role.transfer_logging.arn

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.server_name}"
      Type = "TransferFamily"
    }
  )
}

resource "aws_iam_role" "transfer_logging" {
  name = "${var.project_name}-transfer-logging-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "transfer.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "transfer_logging" {
  role       = aws_iam_role.transfer_logging.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSTransferLoggingAccess"
}

output "server_id" { value = aws_transfer_server.main.id }
output "server_endpoint" { value = aws_transfer_server.main.endpoint }

