# ==============================================================================
# Redshift 모듈 - 데이터 웨어하우스
# ==============================================================================
# Amazon Redshift는 페타바이트 규모의 데이터 웨어하우스 서비스입니다.
#
# Redshift 특징:
# - 컬럼형 스토리지 (고속 쿼리)
# - 대규모 데이터 분석 (PB 규모)
# - 표준 SQL 사용
# - 다양한 BI 도구 통합
# - 자동 백업
#
# Redshift 클러스터:
# - 노드: 컴퓨팅 및 스토리지 단위
# - 리더 노드: 쿼리 조정
# - 컴퓨트 노드: 실제 데이터 처리
#
# Redshift 사용 사례:
# - 비즈니스 인텔리전스
# - 데이터 웨어하우스
# - 대규모 데이터 분석
# - 리포트 생성
#
# Redshift 비용:
# - 노드 시간당 비용 (노드 타입별 다름)
# - 스토리지 비용
# ==============================================================================

resource "aws_redshift_subnet_group" "main" {
  name       = "${var.project_name}-${var.cluster_identifier}-subnet"
  subnet_ids = var.subnet_ids

  tags = merge(var.tags, { Name = "${var.project_name}-${var.cluster_identifier}-subnet", Type = "RedshiftSubnetGroup" })
}

resource "aws_redshift_cluster" "main" {
  cluster_identifier  = "${var.project_name}-${var.cluster_identifier}"
  database_name       = var.database_name
  master_username     = var.master_username
  master_password     = var.master_password
  node_type           = var.node_type
  number_of_nodes     = var.number_of_nodes
  cluster_subnet_group_name = aws_redshift_subnet_group.main.name
  vpc_security_group_ids    = var.security_group_ids

  # 자동 스냅샷
  automated_snapshot_retention_period = 7
  skip_final_snapshot                 = false
  final_snapshot_identifier            = "${var.project_name}-${var.cluster_identifier}-final-${formatdate("YYYY-MM-DD-hhmm", timestamp())}"

  # 암호화
  encrypted = true

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.cluster_identifier}"
      Type = "Redshift"
    }
  )
}

output "cluster_endpoint" { value = aws_redshift_cluster.main.endpoint }
output "cluster_arn" { value = aws_redshift_cluster.main.arn }

