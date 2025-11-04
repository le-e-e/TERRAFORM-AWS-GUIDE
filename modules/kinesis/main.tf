# ==============================================================================
# Kinesis 모듈 - 실시간 데이터 스트리밍
# ==============================================================================
# Amazon Kinesis는 실시간 데이터 스트리밍을 처리하는 서비스입니다.
#
# Kinesis 서비스:
# - Kinesis Data Streams: 실시간 데이터 스트리밍
# - Kinesis Data Firehose: 데이터 전송 및 변환
# - Kinesis Data Analytics: 실시간 분석
# - Kinesis Video Streams: 비디오 스트리밍
#
# Kinesis Data Streams 특징:
# - 실시간 데이터 수집 및 처리
# - 샤드 기반 처리량 확장
# - 여러 소비자 그룹 지원
# - 데이터 보관 기간 설정 가능 (최대 7일)
#
# Kinesis 사용 사례:
# - 실시간 로그 분석
# - 실시간 이벤트 처리
# - 실시간 대시보드
# - IoT 데이터 수집
# - 스트리밍 데이터 파이프라인
#
# Kinesis 비용:
# - 샤드당 시간당 $0.015
# - PUT 페이로드 단위당 $0.014
# - GET 레코드당 $0.000014
# ==============================================================================

resource "aws_kinesis_stream" "main" {
  name             = "${var.project_name}-${var.stream_name}"
  shard_count      = var.shard_count
  retention_period = var.retention_period

  # 암호화 설정
  encryption_type = "KMS"
  # kms_key_id = "alias/aws/kinesis"  # 기본 키 또는 커스텀 키

  # 스트림 모드: PROVISIONED 또는 ON_DEMAND
  stream_mode_details {
    stream_mode = "PROVISIONED"  # 또는 "ON_DEMAND"
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.stream_name}"
      Type = "Kinesis"
    }
  )
}

# ==============================================================================
# Kinesis Data Firehose (선택사항)
# ==============================================================================
# Kinesis Data Firehose는 스트리밍 데이터를 S3, Redshift, Elasticsearch 등으로 전송합니다.
# ==============================================================================
# resource "aws_kinesis_firehose_delivery_stream" "main" {
#   name        = "${var.project_name}-firehose"
#   destination = "s3"
# 
#   s3_configuration {
#     role_arn           = aws_iam_role.firehose.arn
#     bucket_arn         = aws_s3_bucket.main.arn
#     prefix             = "firehose/"
#     error_output_prefix = "errors/"
#   }
# }

output "stream_arn" { value = aws_kinesis_stream.main.arn }
output "stream_name" { value = aws_kinesis_stream.main.name }

