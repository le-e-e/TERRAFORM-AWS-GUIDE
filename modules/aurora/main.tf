# ==============================================================================
# Aurora 모듈 - 고성능 관계형 데이터베이스
# ==============================================================================
# Amazon Aurora는 MySQL 및 PostgreSQL과 호환되는 고성능 데이터베이스입니다.
#
# Aurora 특징:
# - MySQL/PostgreSQL 호환
# - RDS보다 최대 5배 빠른 성능
# - 자동 스케일링 (최대 128TB)
# - 자동 백업 및 복구
# - 다중 리전 복제
# - 읽기 전용 복제본 자동 스케일링
#
# Aurora 엔진:
# - aurora-mysql: MySQL 호환
# - aurora-postgresql: PostgreSQL 호환
#
# Aurora 클러스터:
# - 클러스터: 여러 인스턴스 그룹
# - Writer 인스턴스: 쓰기 작업 처리
# - Reader 인스턴스: 읽기 작업 처리 (최대 15개)
#
# Aurora 사용 사례:
# - 고성능 웹 애플리케이션
# - 읽기 집약적 애플리케이션
# - 글로벌 애플리케이션
# - 엔터프라이즈 데이터베이스
#
# Aurora 비용:
# - 인스턴스 시간당 비용
# - 스토리지 비용 (GB당)
# - I/O 요청 비용
# ==============================================================================

resource "aws_rds_cluster" "main" {
  cluster_identifier      = "${var.project_name}-${var.cluster_identifier}"
  engine                  = var.engine
  engine_version          = var.engine_version
  database_name           = var.database_name
  master_username         = var.master_username
  master_password         = var.master_password
  backup_retention_period = 7
  preferred_backup_window = "03:00-04:00"
  db_subnet_group_name    = aws_db_subnet_group.main.name
  vpc_security_group_ids  = var.security_group_ids
  skip_final_snapshot     = false
  final_snapshot_identifier = "${var.project_name}-${var.cluster_identifier}-final-${formatdate("YYYY-MM-DD-hhmm", timestamp())}"
  storage_encrypted       = true

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.cluster_identifier}"
      Type = "Aurora"
    }
  )
}

resource "aws_db_subnet_group" "main" {
  name       = "${var.project_name}-${var.cluster_identifier}-subnet"
  subnet_ids = var.subnet_ids

  tags = merge(var.tags, { Name = "${var.project_name}-${var.cluster_identifier}-subnet", Type = "DBSubnetGroup" })
}

resource "aws_rds_cluster_instance" "main" {
  count              = 1  # Writer 인스턴스
  identifier         = "${var.project_name}-${var.cluster_identifier}-${count.index}"
  cluster_identifier = aws_rds_cluster.main.id
  instance_class     = var.instance_class
  engine             = var.engine
  engine_version     = var.engine_version

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.cluster_identifier}-${count.index}"
      Type = "AuroraInstance"
    }
  )
}

# 읽기 전용 복제본 (선택사항)
# resource "aws_rds_cluster_instance" "readers" {
#   count              = 2  # Reader 인스턴스 개수
#   identifier         = "${var.project_name}-${var.cluster_identifier}-reader-${count.index}"
#   cluster_identifier = aws_rds_cluster.main.id
#   instance_class     = var.instance_class
#   engine             = var.engine
# }

output "cluster_endpoint" { value = aws_rds_cluster.main.endpoint }
output "cluster_reader_endpoint" { value = aws_rds_cluster.main.reader_endpoint }

