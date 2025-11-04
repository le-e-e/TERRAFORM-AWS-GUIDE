# ==============================================================================
# CodeBuild 모듈 변수 정의 파일
# ==============================================================================
# 이 파일은 CodeBuild 모듈에서 사용할 변수들을 정의합니다.
# CodeBuild는 소스 코드를 컴파일하고 테스트하는 빌드 서비스입니다.
# ==============================================================================

# ==============================================================================
# 프로젝트 이름 (project_name)
# ==============================================================================
# 모든 리소스의 이름에 사용되는 기본 프로젝트 이름입니다.
#
# 사용 목적:
# - CodeBuild 프로젝트 이름 생성: "${project_name}-${build_project_name}"
# - IAM 역할 이름 생성: "${project_name}-codebuild-role"
# - 리소스 그룹화 및 관리
#
# 예시:
# - "my-web-app"
# - "backend-api"
# ==============================================================================
variable "project_name" {
  description = "프로젝트 이름 (모든 리소스 이름의 접두사로 사용)"
  type        = string
  
  # 필수 변수이므로 default 값이 없습니다
}

# ==============================================================================
# 빌드 프로젝트 이름 (build_project_name)
# ==============================================================================
# 생성할 CodeBuild 프로젝트의 이름입니다.
#
# 최종 프로젝트 이름:
# - "${project_name}-${build_project_name}" 형식으로 생성됨
# - 예: "my-web-app-backend-build"
#
# 이름 규칙:
# - 영문자, 숫자, 하이픈(-), 언더스코어(_) 사용 가능
# - 의미 있는 이름 사용 권장
#
# 예시:
# - "backend-build"
# - "frontend-build"
# - "api-tests"
# - "docker-build"
#
# 여러 빌드 프로젝트가 필요한 경우:
# - 각각 별도로 모듈을 호출하거나
# - 여러 build_project_name으로 모듈을 여러 번 호출
# ==============================================================================
variable "build_project_name" {
  description = "CodeBuild 프로젝트 이름 (예: 'backend-build', 'frontend-build')"
  type        = string
  
  # 필수 변수이므로 default 값이 없습니다
}

# ==============================================================================
# 소스 위치 (source_location)
# ==============================================================================
# 빌드할 소스 코드의 위치입니다.
#
# 지원하는 소스 타입:
# 1. GitHub
#    - HTTPS: "https://github.com/username/repository.git"
#    - SSH: "git@github.com:username/repository.git"
#    - 예: "https://github.com/mycompany/my-app.git"
#
# 2. AWS CodeCommit
#    - 형식: "https://git-codecommit.region.amazonaws.com/v1/repos/repo-name"
#    - 예: "https://git-codecommit.us-east-1.amazonaws.com/v1/repos/my-repo"
#
# 3. S3
#    - 형식: "s3://bucket-name/path/to/source.zip"
#    - 예: "s3://my-bucket/source-code.zip"
#
# 4. Bitbucket
#    - 형식: "https://bitbucket.org/username/repository.git"
#
# 프라이빗 저장소:
# - GitHub: OAuth 토큰 또는 Personal Access Token 필요
# - CodeCommit: IAM 권한 필요
# - S3: IAM 권한 필요
#
# 공개 저장소:
# - GitHub: 인증 불필요
# - URL만 제공하면 됨
#
# 주의사항:
# - URL이 정확해야 빌드가 성공합니다
# - 프라이빗 저장소는 인증 설정 필요
# - 브랜치/태그 지정은 buildspec.yml에서 가능
# ==============================================================================
variable "source_location" {
  description = "소스 코드 위치 URL (GitHub, CodeCommit, S3 등, 예: 'https://github.com/username/repo.git')"
  type        = string
  default     = "https://github.com/example/repo.git"  # 기본값: 예시 URL (실제로는 변경 필요)
}

# ==============================================================================
# 빌드 이미지 (build_image)
# ==============================================================================
# 빌드에 사용할 Docker 이미지입니다.
#
# AWS 제공 이미지:
# 1. "aws/codebuild/standard:5.0" (기본값, 권장)
#    - 최신 표준 이미지
#    - Python, Node.js, Java, Go, Ruby, PHP 등 포함
#    - Docker, AWS CLI 포함
#    - 대부분의 프로젝트에 적합
#
# 2. "aws/codebuild/standard:4.0"
#    - 이전 버전
#    - 호환성 유지가 필요한 경우 사용
#
# 3. "aws/codebuild/amazonlinux2-x86_64-standard:3.0"
#    - Amazon Linux 2 기반
#    - 특정 버전 고정이 필요한 경우
#
# 4. "aws/codebuild/amazonlinux2-aarch64-standard:3.0"
#    - ARM 기반 (Apple Silicon 등)
#    - ARM 아키텍처용 빌드
#
# 5. "aws/codebuild/windows-base:2019-2.0"
#    - Windows 기반
#    - .NET 애플리케이션 빌드
#
# 커스텀 이미지:
# - ECR에 업로드한 커스텀 이미지 사용 가능
# - 형식: "123456789012.dkr.ecr.region.amazonaws.com/my-image:latest"
# - 특정 도구나 라이브러리가 필요한 경우 사용
#
# 선택 가이드:
# - Python 프로젝트: standard 이미지 (Python 포함)
# - Node.js 프로젝트: standard 이미지 (Node.js 포함)
# - Java 프로젝트: standard 이미지 (Java, Maven, Gradle 포함)
# - .NET 프로젝트: windows-base 이미지
# - 특정 버전 필요: 커스텀 이미지
#
# 주의사항:
# - 이미지 버전은 주기적으로 업데이트됨
# - 특정 버전 고정이 필요한 경우 태그 사용
# - 최신 버전 사용 권장 (보안 패치 포함)
# ==============================================================================
variable "build_image" {
  description = "빌드에 사용할 Docker 이미지 (예: 'aws/codebuild/standard:5.0', 커스텀 이미지 ARN)"
  type        = string
  default     = "aws/codebuild/standard:5.0"  # 기본값: 최신 표준 이미지
}

# ==============================================================================
# 컴퓨트 타입 (compute_type)
# ==============================================================================
# 빌드에 사용할 컴퓨팅 리소스의 크기입니다.
#
# 옵션:
# 1. "BUILD_GENERAL1_SMALL" (기본값)
#    - RAM: 3GB
#    - vCPU: 2개
#    - 비용: 시간당 $0.02
#    - 사용: 소규모 프로젝트, 간단한 빌드
#    - 프리티어: 월 100분 무료
#
# 2. "BUILD_GENERAL1_MEDIUM" (권장)
#    - RAM: 7GB
#    - vCPU: 4개
#    - 비용: 시간당 $0.04
#    - 사용: 일반적인 프로젝트, 대부분의 경우
#    - 빌드 시간 단축 (더 빠른 빌드)
#
# 3. "BUILD_GENERAL1_LARGE"
#    - RAM: 15GB
#    - vCPU: 8개
#    - 비용: 시간당 $0.08
#    - 사용: 대형 프로젝트, 메모리 집약적 빌드
#    - 예: 대규모 컴파일, Docker 이미지 빌드
#
# 선택 가이드:
# - 소규모 프로젝트 (빌드 시간 < 5분): SMALL
# - 일반적인 프로젝트 (빌드 시간 5-15분): MEDIUM (권장)
# - 대형 프로젝트 (빌드 시간 > 15분): LARGE
# - 메모리 부족 에러 발생 시: 더 큰 타입으로 업그레이드
#
# 비용 고려:
# - SMALL: 가장 저렴, 하지만 느림
# - MEDIUM: 균형잡힌 선택 (가격 대비 성능)
# - LARGE: 빠르지만 비쌈
#
# 권장:
# - 처음에는 MEDIUM으로 시작
# - 빌드 시간이 너무 길면 LARGE로 업그레이드
# - 비용 절감이 중요하면 SMALL로 다운그레이드
# ==============================================================================
variable "compute_type" {
  description = "컴퓨트 타입 (SMALL: 3GB/2vCPU, MEDIUM: 7GB/4vCPU 권장, LARGE: 15GB/8vCPU)"
  type        = string
  default     = "BUILD_GENERAL1_SMALL"  # 기본값: SMALL (비용 절감)
  
  # validation 예시 (선택사항):
  # validation {
  #   condition = contains([
  #     "BUILD_GENERAL1_SMALL",
  #     "BUILD_GENERAL1_MEDIUM",
  #     "BUILD_GENERAL1_LARGE"
  #   ], var.compute_type)
  #   error_message = "컴퓨트 타입은 BUILD_GENERAL1_SMALL, MEDIUM, LARGE 중 하나여야 합니다."
  # }
}

# ==============================================================================
# 공통 태그 (tags)
# ==============================================================================
# 모든 리소스에 적용될 공통 태그입니다.
#
# 태그 사용 목적:
# - 리소스 관리 및 그룹화
# - 비용 추적 (빌드 프로젝트별 비용 집계)
# - 자동화 정책 적용
#
# 예시:
# tags = {
#   Environment = "production"
#   Project     = "my-web-app"
#   Team        = "backend"
#   ManagedBy   = "Terraform"
#   BuildType   = "CI"
# }
# ==============================================================================
variable "tags" {
  description = "공통 태그 맵 (모든 리소스에 적용될 키-값 쌍)"
  type        = map(string)
  default     = {}  # 기본값: 빈 맵 (태그 없음)
}

