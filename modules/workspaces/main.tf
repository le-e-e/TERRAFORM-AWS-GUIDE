# ==============================================================================
# WorkSpaces 모듈 - 가상 데스크톱
# ==============================================================================
# Amazon WorkSpaces는 클라우드 기반 가상 데스크톱 서비스입니다.
#
# WorkSpaces 특징:
# - 완전 관리형 가상 데스크톱
# - Windows/Linux 지원
# - 다양한 번들 타입
# - 자동 스케일링
# - 암호화 지원
#
# WorkSpaces 사용 사례:
# - 원격 작업
# - 개발 환경
# - 보안 강화된 데스크톱
# - BYOD (Bring Your Own Device)
#
# WorkSpaces 비용:
# - 번들 타입별 시간당 비용
# - AutoStop: 사용 중일 때만 과금
# - AlwaysOn: 24/7 실행 (월 비용)
# ==============================================================================

resource "aws_workspaces_workspace" "main" {
  directory_id = var.directory_id
  user_name    = var.user_name
  bundle_id    = var.bundle_id

  # 루트 볼륨 암호화
  root_volume_encryption_enabled = true

  # 사용자 볼륨 암호화
  user_volume_encryption_enabled = true

  # 실행 모드
  # AUTO_STOP: 사용하지 않을 때 자동 중지 (비용 절감)
  # ALWAYS_ON: 항상 실행
  running_mode = "AUTO_STOP"
  running_mode_auto_stop_timeout_in_minutes = 60

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.user_name}"
      Type = "WorkSpaces"
    }
  )
}

output "workspace_id" { value = aws_workspaces_workspace.main.id }

