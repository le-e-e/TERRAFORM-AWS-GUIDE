# ==============================================================================
# Neptune 모듈 - 그래프 데이터베이스
# ==============================================================================
# Amazon Neptune은 그래프 데이터베이스 서비스입니다.
#
# Neptune 특징:
# - 그래프 데이터베이스 (노드와 엣지)
# - Gremlin 및 SPARQL 쿼리 지원
# - 고성능 그래프 쿼리
# - 완전 관리형
# - 고가용성
#
# Neptune 사용 사례:
# - 소셜 네트워크 분석
# - 추천 시스템
# - 사기 탐지
# - 지식 그래프
# - 관계 분석
#
# Neptune 비용:
# - 인스턴스 시간당 비용
# - 스토리지 비용
# ==============================================================================

resource "aws_neptune_subnet_group" "main" {
  name       = "${var.project_name}-${var.cluster_identifier}-subnet"
  subnet_ids = var.subnet_ids

  tags = merge(var.tags, { Name = "${var.project_name}-${var.cluster_identifier}-subnet", Type = "NeptuneSubnetGroup" })
}

resource "aws_neptune_cluster" "main" {
  cluster_identifier                  = "${var.project_name}-${var.cluster_identifier}"
  engine                              = "neptune"
  backup_retention_period             = 7
  preferred_backup_window             = "03:00-04:00"
  skip_final_snapshot                = false
  final_snapshot_identifier           = "${var.project_name}-${var.cluster_identifier}-final-${formatdate("YYYY-MM-DD-hhmm", timestamp())}"
  db_subnet_group_name                = aws_neptune_subnet_group.main.name
  vpc_security_group_ids              = var.security_group_ids
  storage_encrypted                   = true
  iam_database_authentication_enabled = true

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.cluster_identifier}"
      Type = "Neptune"
    }
  )
}

resource "aws_neptune_cluster_instance" "main" {
  count              = 1
  identifier         = "${var.project_name}-${var.cluster_identifier}-${count.index}"
  cluster_identifier = aws_neptune_cluster.main.id
  instance_class     = var.instance_class

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.cluster_identifier}-${count.index}"
      Type = "NeptuneInstance"
    }
  )
}

output "cluster_endpoint" { value = aws_neptune_cluster.main.endpoint }

