# ==============================================================================
# DocumentDB 모듈 - MongoDB 호환 데이터베이스
# ==============================================================================
# Amazon DocumentDB는 MongoDB와 호환되는 관리형 NoSQL 데이터베이스입니다.
#
# DocumentDB 특징:
# - MongoDB 호환 API
# - 완전 관리형
# - 자동 백업
# - 고가용성 (다중 AZ)
# - 자동 스케일링
#
# DocumentDB 사용 사례:
# - MongoDB 애플리케이션 마이그레이션
# - 문서 데이터베이스
# - 컨텐츠 관리
# - 카탈로그 관리
#
# DocumentDB 비용:
# - 인스턴스 시간당 비용
# - 스토리지 비용
# ==============================================================================

resource "aws_docdb_subnet_group" "main" {
  name       = "${var.project_name}-${var.cluster_identifier}-subnet"
  subnet_ids = var.subnet_ids

  tags = merge(var.tags, { Name = "${var.project_name}-${var.cluster_identifier}-subnet", Type = "DocumentDBSubnetGroup" })
}

resource "aws_docdb_cluster" "main" {
  cluster_identifier      = "${var.project_name}-${var.cluster_identifier}"
  engine                  = "docdb"
  master_username         = var.master_username
  master_password         = var.master_password
  db_subnet_group_name    = aws_docdb_subnet_group.main.name
  vpc_security_group_ids   = var.security_group_ids
  backup_retention_period  = 7
  preferred_backup_window  = "03:00-04:00"
  skip_final_snapshot      = false
  final_snapshot_identifier = "${var.project_name}-${var.cluster_identifier}-final-${formatdate("YYYY-MM-DD-hhmm", timestamp())}"
  storage_encrypted        = true

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.cluster_identifier}"
      Type = "DocumentDB"
    }
  )
}

resource "aws_docdb_cluster_instance" "main" {
  count              = 1
  identifier         = "${var.project_name}-${var.cluster_identifier}-${count.index}"
  cluster_identifier = aws_docdb_cluster.main.id
  instance_class     = var.instance_class

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.cluster_identifier}-${count.index}"
      Type = "DocumentDBInstance"
    }
  )
}

output "cluster_endpoint" { value = aws_docdb_cluster.main.endpoint }

