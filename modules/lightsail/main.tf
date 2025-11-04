# ==============================================================================
# Lightsail 모듈 - 간단한 가상 서버
# ==============================================================================
# Amazon Lightsail은 간단한 가상 서버를 쉽게 시작할 수 있는 서비스입니다.
#
# Lightsail 특징:
# - 간단한 가격 구조 (월 정액제)
# - 미리 구성된 애플리케이션
# - 고정 IP 주소
# - 자동 스냅샷
# - 간단한 네트워크 설정
#
# Lightsail vs EC2:
# - Lightsail: 간단하고 예측 가능한 가격
# - EC2: 더 많은 제어 및 옵션
#
# Lightsail 사용 사례:
# - 간단한 웹사이트
# - 개발/테스트 환경
# - 소규모 애플리케이션
# - 블로그
#
# Lightsail 비용:
# - 번들별 월 정액제 ($3.50 ~ $160)
# - 예측 가능한 비용
# ==============================================================================

resource "aws_lightsail_instance" "main" {
  name              = "${var.project_name}-${var.instance_name}"
  availability_zone = var.availability_zone
  blueprint_id      = var.blueprint_id
  bundle_id         = var.bundle_id

  # 키 페어 (선택사항)
  # key_pair_name = var.key_pair_name

  # 사용자 데이터 (선택사항)
  # user_data = var.user_data

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.instance_name}"
      Type = "Lightsail"
    }
  )
}

# 고정 IP 주소
resource "aws_lightsail_static_ip" "main" {
  name = "${var.project_name}-${var.instance_name}-ip"
}

resource "aws_lightsail_static_ip_attachment" "main" {
  static_ip_name = aws_lightsail_static_ip.main.id
  instance_name  = aws_lightsail_instance.main.id
}

output "instance_id" { value = aws_lightsail_instance.main.id }
output "public_ip" { value = aws_lightsail_static_ip.main.ip_address }

