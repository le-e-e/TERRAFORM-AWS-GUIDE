# ==============================================================================
# EFS 모듈 - 완전 관리형 파일 시스템 생성
# ==============================================================================
# Amazon EFS (Elastic File System)는 완전 관리형 NFS 파일 시스템입니다.
#
# EFS 특징:
# - 완전 관리형: 서버 관리 불필요
# - 탄력적: 자동으로 확장/축소
# - 공유 저장소: 여러 EC2 인스턴스가 동시에 접근 가능
# - 높은 가용성: 여러 가용 영역에 자동 복제
# - NFS 프로토콜: 표준 NFS v4 사용
#
# EFS 사용 사례:
# - 컨텐츠 관리 시스템 (CMS)
# - 웹 서버 공유 저장소
# - 애플리케이션 데이터 공유
# - 데이터베이스 백업
# - 컨테이너 공유 볼륨 (ECS, EKS)
# - 머신러닝 모델 공유
#
# EFS vs EBS:
# - EFS: 여러 인스턴스가 공유, 네트워크 파일 시스템
# - EBS: 단일 인스턴스에 연결, 블록 스토리지
#
# EFS 성능 모드:
# - generalPurpose: 일반적인 워크로드용 (기본값)
# - maxIO: 높은 처리량이 필요한 워크로드용
#
# EFS 처리량 모드:
# - bursting: 파일 시스템 크기에 따라 자동 처리량 조정
# - provisioned: 일정한 처리량 보장 (비용 발생)
# ==============================================================================

# ==============================================================================
# 1. EFS 파일 시스템 생성
# ==============================================================================
# EFS 파일 시스템은 여러 EC2 인스턴스가 공유할 수 있는 네트워크 파일 시스템입니다.
#
# 주요 속성:
# - creation_token: 고유 식별자 (선택사항, name 사용 시 자동 생성)
# - performance_mode: 성능 모드
# - throughput_mode: 처리량 모드
# - encrypted: 암호화 활성화
#
# 생성 토큰 (Creation Token):
# - 파일 시스템의 고유 식별자
# - 같은 토큰으로 재생성 시 기존 파일 시스템 재사용
# - 생략 시 자동 생성
#
# 암호화:
# - 전송 중 암호화: TLS 1.2 사용
# - 저장 시 암호화: AWS KMS 키 사용 (기본 키 또는 사용자 지정 키)
# ==============================================================================
resource "aws_efs_file_system" "main" {
  creation_token   = "${var.project_name}-${var.file_system_name}"
  performance_mode = var.performance_mode
  throughput_mode  = var.throughput_mode

  # 프로비저닝된 처리량 (provisioned 모드일 때만 필요)
  provisioned_throughput_in_mibps = var.throughput_mode == "provisioned" ? var.provisioned_throughput_in_mibps : null

  # 암호화 설정
  encrypted = var.encrypted

  # 생명주기 정책 (선택사항)
  # 자주 접근하지 않는 파일을 자동으로 Infrequent Access 스토리지 클래스로 이동
  # lifecycle_policy {
  #   transition_to_ia = "AFTER_30_DAYS"  # 30일 후 IA로 이동
  # }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.file_system_name}"
      Type = "EFS"
    }
  )
}

# ==============================================================================
# 2. EFS 마운트 타겟 생성
# ==============================================================================
# 마운트 타겟은 각 가용 영역의 서브넷에서 EFS 파일 시스템에 접근할 수 있게 해줍니다.
#
# 마운트 타겟 특징:
# - 각 가용 영역마다 하나의 마운트 타겟 필요
# - 서브넷에 IP 주소 할당
# - 보안 그룹으로 접근 제어
#
# 마운트 방법:
# - EC2 인스턴스에서: sudo mount -t efs fs-xxxxx:/ /mnt/efs
# - ECS/EKS에서: 볼륨으로 마운트
#
# 보안 그룹 규칙:
# - 인바운드: NFS 포트 (2049)에서 EC2 인스턴스 보안 그룹 허용
# - 아웃바운드: 모든 트래픽 허용
# ==============================================================================
resource "aws_efs_mount_target" "main" {
  count = length(var.subnet_ids)

  file_system_id  = aws_efs_file_system.main.id
  subnet_id       = var.subnet_ids[count.index]
  security_groups = var.security_group_ids
}

# ==============================================================================
# 3. EFS 백업 정책 (선택사항)
# ==============================================================================
# EFS 백업은 AWS Backup 서비스를 통해 관리됩니다.
# 자동 백업을 설정하려면 AWS Backup 플랜을 별도로 구성해야 합니다.
# ==============================================================================
# resource "aws_efs_backup_policy" "main" {
#   file_system_id = aws_efs_file_system.main.id
# 
#   backup_policy {
#     status = "ENABLED"
#   }
# }

