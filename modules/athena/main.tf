# ==============================================================================
# Athena 모듈 - 서버리스 쿼리 서비스
# ==============================================================================
# Amazon Athena는 S3에 저장된 데이터를 SQL로 쿼리하는 서버리스 서비스입니다.
#
# Athena 특징:
# - 서버리스: 인프라 관리 불필요
# - 표준 SQL 사용
# - S3 데이터 직접 쿼리
# - 다양한 데이터 포맷 지원 (CSV, JSON, Parquet, ORC 등)
# - 빠른 쿼리 성능 (컬럼형 포맷 사용 시)
#
# Athena 사용 사례:
# - 로그 분석
# - 데이터 레이크 쿼리
# - 비즈니스 인텔리전스
# - ETL 작업
# - 임시 데이터 분석
#
# Athena 비용:
# - 스캔한 데이터 GB당 $5
# - 쿼리당 최소 10MB 과금
# - 프리티어: 처음 10TB 스캔 무료
# ==============================================================================

resource "aws_athena_database" "main" {
  name   = var.database_name
  bucket = var.s3_location

  # 암호화 설정 (선택사항)
  encryption_configuration {
    encryption_option = "SSE_S3"
  }

  tags = merge(
    var.tags,
    {
      Name = var.database_name
      Type = "Athena"
    }
  )
}

# ==============================================================================
# Athena 작업 그룹 (선택사항)
# ==============================================================================
# 작업 그룹은 쿼리 실행을 제어하고 비용을 관리합니다.
# ==============================================================================
resource "aws_athena_workgroup" "main" {
  name = "${var.project_name}-workgroup"
  description = "Athena workgroup for ${var.project_name}"

  # 쿼리 결과 설정
  configuration {
    result_configuration {
      output_location = "${var.s3_location}/query-results/"
      encryption_configuration {
        encryption_option = "SSE_S3"
      }
    }

    # 쿼리 실행 제한
    enforce_workgroup_configuration = true
    publish_cloudwatch_metrics_enabled = true
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-workgroup"
      Type = "Athena-Workgroup"
    }
  )
}

output "database_name" { value = aws_athena_database.main.name }
output "workgroup_name" { value = aws_athena_workgroup.main.name }

