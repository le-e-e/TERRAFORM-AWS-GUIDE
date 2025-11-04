# ==============================================================================
# RDS 모듈 - 관리형 데이터베이스 생성
# ==============================================================================
# RDS (Relational Database Service)는 AWS의 관리형 관계형 데이터베이스 서비스입니다.
#
# RDS 특징:
# - 자동 백업: 매일 자동 백업 수행
# - 자동 패치: 데이터베이스 엔진 자동 업데이트
# - 자동 스케일링: 스토리지 자동 확장 가능
# - 다중 AZ 배포: 고가용성 구성 가능
# - 읽기 전용 복제본: 읽기 성능 향상
#
# 지원하는 데이터베이스:
# - MySQL: 가장 인기 있는 오픈소스 데이터베이스
# - PostgreSQL: 고급 기능을 가진 오픈소스 데이터베이스
# - MariaDB: MySQL 호환 데이터베이스
# - Oracle: 엔터프라이즈 데이터베이스
# - SQL Server: Microsoft 데이터베이스
# - Aurora: AWS 고성능 데이터베이스 (MySQL/PostgreSQL 호환)
#
# RDS 비용:
# - 인스턴스 타입별 시간당 비용
# - 스토리지 비용
# - 백업 스토리지 비용
# - 데이터 전송 비용
# - 프리티어: db.t2.micro/db.t3.micro, 20GB 스토리지, 750시간/월
# ==============================================================================

# ==============================================================================
# 1. RDS 서브넷 그룹 생성
# ==============================================================================
# RDS 인스턴스는 여러 가용 영역에 걸쳐 배치될 수 있습니다.
# 서브넷 그룹은 RDS 인스턴스가 사용할 수 있는 서브넷을 정의합니다.
#
# 서브넷 그룹 요구사항:
# - 최소 2개의 서브넷 (다른 가용 영역)
# - 프라이빗 서브넷 권장 (보안)
# - 각 서브넷은 다른 가용 영역에 있어야 함
#
# 다중 AZ 배포:
# - 한 가용 영역에 장애가 발생해도 다른 AZ에서 계속 작동
# - 자동 페일오버 (Automatic Failover)
# - 고가용성 보장
# ==============================================================================
resource "aws_db_subnet_group" "main" {
  name       = "${var.project_name}-db-subnet-group"
  subnet_ids = var.subnet_ids  # 프라이빗 서브넷 리스트

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-db-subnet-group"
      Type = "DBSubnetGroup"
    }
  )
}

# ==============================================================================
# 2. RDS 파라미터 그룹 생성 (선택사항)
# ==============================================================================
# 파라미터 그룹은 데이터베이스 엔진 설정을 관리합니다.
# 기본 파라미터 그룹을 사용할 수도 있지만,
# 커스텀 설정이 필요하면 별도로 생성합니다.
#
# 파라미터 그룹 사용 사례:
# - 문자 인코딩 설정 (utf8mb4)
# - 타임존 설정
# - 성능 튜닝 파라미터
# - 로그 설정
# ==============================================================================
resource "aws_db_parameter_group" "main" {
  name   = "${var.project_name}-db-params"
  family = var.engine == "mysql" ? "mysql8.0" : var.engine == "postgres" ? "postgres15" : "mysql8.0"

  # 예: 문자 인코딩 설정
  parameter {
    name  = "character_set_server"
    value = "utf8mb4"
  }

  parameter {
    name  = "character_set_client"
    value = "utf8mb4"
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-db-params"
      Type = "DBParameterGroup"
    }
  )
}

# ==============================================================================
# 3. RDS 인스턴스 생성
# ==============================================================================
# 실제 데이터베이스 인스턴스를 생성합니다.
#
# 주요 속성:
# - engine: 데이터베이스 엔진 (mysql, postgres 등)
# - engine_version: 엔진 버전
# - instance_class: 인스턴스 타입 (CPU, 메모리)
# - allocated_storage: 할당 스토리지 (GB)
# - storage_type: 스토리지 타입 (gp2, gp3, io1 등)
# - db_name: 데이터베이스 이름
# - username/password: 마스터 사용자 자격 증명
# - db_subnet_group_name: 서브넷 그룹
# - vpc_security_group_ids: 보안 그룹
# - backup_retention_period: 백업 보관 기간
# - backup_window: 백업 시간대
# - maintenance_window: 유지보수 시간대
#
# 보안 설정:
# - publicly_accessible = false: 인터넷에서 직접 접근 불가
# - vpc_security_group_ids: 특정 보안 그룹만 접근 허용
# - 프라이빗 서브넷에 배치: 추가 보안 계층
#
# 백업 설정:
# - backup_retention_period: 백업 보관 기간 (일)
# - backup_window: 백업 수행 시간 (UTC)
# - automated_backups: 자동 백업 활성화
#
# 유지보수:
# - maintenance_window: 패치 및 업데이트 시간대
# - auto_minor_version_upgrade: 자동 마이너 버전 업그레이드
# ==============================================================================
resource "aws_db_instance" "main" {
  # 기본 식별자
  identifier = "${var.project_name}-db"
  db_name     = var.db_name

  # 엔진 설정
  engine         = var.engine
  engine_version = var.engine_version
  instance_class = var.instance_class

  # 스토리지 설정
  allocated_storage     = var.allocated_storage
  max_allocated_storage = var.allocated_storage * 2  # 자동 스토리지 확장 최대 크기
  storage_type          = var.storage_type
  storage_encrypted     = true  # 암호화 활성화 (보안 강화)

  # 자격 증명
  username = var.db_username
  password = var.db_password  # ⚠️ 보안: 실제 환경에서는 AWS Secrets Manager 사용 권장

  # 네트워크 설정
  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = var.security_group_ids
  publicly_accessible    = false  # 인터넷에서 직접 접근 불가 (보안)

  # 파라미터 그룹
  parameter_group_name = aws_db_parameter_group.main.name

  # 백업 설정
  backup_retention_period = var.backup_retention_period  # 백업 보관 기간 (일)
  backup_window          = var.backup_window             # 백업 시간대 (UTC)
  skip_final_snapshot    = false                         # 삭제 시 최종 스냅샷 생성
  final_snapshot_identifier = "${var.project_name}-db-final-snapshot-${formatdate("YYYY-MM-DD-hhmm", timestamp())}"

  # 유지보수 설정
  maintenance_window         = var.maintenance_window
  auto_minor_version_upgrade = true  # 자동 마이너 버전 업그레이드

  # 성능 및 모니터링
  performance_insights_enabled = false  # 성능 인사이트 (비용 발생)
  monitoring_interval          = 0      # 향상된 모니터링 (0 = 비활성화, 0/60 = 활성화)

  # 삭제 보호
  deletion_protection = false  # 개발 환경에서는 false, 프로덕션에서는 true 권장

  # 태그
  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-db"
      Type = "RDS"
    }
  )
}

# ==============================================================================
# 4. RDS 읽기 전용 복제본 (선택사항)
# ==============================================================================
# 읽기 전용 복제본은 읽기 성능을 향상시키고 읽기 작업 부하를 분산합니다.
#
# 읽기 전용 복제본 특징:
# - 읽기 전용: 쓰기 작업 불가
# - 비동기 복제: 마스터와 자동 동기화
# - 읽기 성능 향상: 여러 복제본으로 읽기 부하 분산
# - 고가용성: 마스터 장애 시 복제본을 마스터로 승격 가능
#
# 사용 사례:
# - 읽기 집약적 애플리케이션
# - 보고서 생성
# - 데이터 분석
# ==============================================================================
# resource "aws_db_instance" "read_replica" {
#   identifier = "${var.project_name}-db-read-replica"
#   replicate_source_db = aws_db_instance.main.identifier
#   instance_class      = var.instance_class
#   publicly_accessible = false
# 
#   vpc_security_group_ids = var.security_group_ids
# 
#   tags = merge(
#     var.tags,
#     {
#       Name = "${var.project_name}-db-read-replica"
#       Type = "RDSReadReplica"
#     }
#   )
# }

