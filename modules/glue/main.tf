# ==============================================================================
# Glue 모듈 - ETL 서비스
# ==============================================================================
# AWS Glue는 데이터 추출, 변환, 로드(ETL) 작업을 수행하는 서비스입니다.
#
# Glue 특징:
# - 서버리스 ETL
# - 자동 스키마 감지
# - 데이터 크롤링
# - 데이터 카탈로그
# - Apache Spark 기반
#
# Glue 구성 요소:
# - Data Catalog: 메타데이터 저장소
# - Crawler: 스키마 자동 감지
# - ETL Job: 데이터 변환 작업
# - Database: 논리적 데이터 그룹
#
# Glue 사용 사례:
# - 데이터 레이크 구축
# - 데이터 변환
# - 데이터 정제
# - 데이터 웨어하우스 준비
#
# Glue 비용:
# - 크롤러: 크롤링 시간당 과금
# - ETL 작업: DPU (Data Processing Unit) 시간당 과금
# ==============================================================================

resource "aws_glue_catalog_database" "main" {
  name = var.database_name

  tags = merge(
    var.tags,
    {
      Name = var.database_name
      Type = "Glue"
    }
  )
}

resource "aws_glue_crawler" "main" {
  database_name = aws_glue_catalog_database.main.name
  name          = var.crawler_name
  role          = var.iam_role_arn

  s3_target {
    path = var.s3_target_path
  }

  # 스케줄 설정 (선택사항)
  schedule = "cron(0 0 * * ? *)"  # 매일 자정

  tags = merge(
    var.tags,
    {
      Name = var.crawler_name
      Type = "Glue-Crawler"
    }
  )
}

output "database_name" { value = aws_glue_catalog_database.main.name }
output "crawler_name" { value = aws_glue_crawler.main.name }

