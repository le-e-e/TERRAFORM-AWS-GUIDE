# ==============================================================================
# VPC 모듈 - AWS 네트워크 인프라 구성
# ==============================================================================
# 이 파일은 VPC(가상 사설 클라우드)와 관련된 모든 네트워크 리소스를 생성합니다.
# 
# 생성되는 리소스:
# 1. VPC: 가상 네트워크 (가상의 데이터 센터)
# 2. Internet Gateway: 인터넷 연결 게이트
# 3. Public Subnets: 인터넷에 직접 접근 가능한 서브넷
# 4. Private Subnets: 인터넷에 직접 접근 불가능한 서브넷 (보안 강화)
# 5. NAT Gateway: 프라이빗 서브넷의 아웃바운드 인터넷 접근
# 6. Route Tables: 트래픽 라우팅 규칙
# 7. Elastic IPs: NAT Gateway용 고정 IP 주소
# ==============================================================================

# ==============================================================================
# 1. VPC (Virtual Private Cloud) 생성
# ==============================================================================
# VPC는 AWS 클라우드 내에서 논리적으로 격리된 네트워크 공간입니다.
# 실제 데이터 센터의 네트워크와 같은 역할을 합니다.
#
# 주요 속성:
# - cidr_block: VPC의 IP 주소 범위 (예: 10.0.0.0/16)
# - enable_dns_hostnames: DNS 호스트 이름 자동 할당 (true 권장)
# - enable_dns_support: DNS 해석 지원 (true 권장)
#
# 리소스 참조 방법:
# - aws_vpc.main.id: VPC의 고유 ID (다른 리소스에서 참조 시 사용)
# - aws_vpc.main.cidr_block: VPC의 CIDR 블록
#
# tags.merge() 함수:
# - 여러 태그 맵을 하나로 합치는 함수
# - var.tags (공통 태그) + Name 태그를 결합
# ==============================================================================
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr  # VPC의 IP 주소 범위 (예: 10.0.0.0/16)
  enable_dns_hostnames = true          # DNS 호스트 이름 자동 할당 활성화
  enable_dns_support   = true           # DNS 해석 지원 활성화

  # 태그 병합: 공통 태그 + VPC 이름 태그
  tags = merge(
    var.tags,  # 공통 태그 (Environment, ManagedBy 등)
    {
      Name = "${var.project_name}-vpc"  # 리소스 이름: "eks-security-vpc"
    }
  )
}

# ==============================================================================
# 2. Internet Gateway (인터넷 게이트웨이) 생성
# ==============================================================================
# 인터넷 게이트웨이는 VPC와 인터넷을 연결하는 수평적으로 확장 가능한 게이트웨이입니다.
# 퍼블릭 서브넷의 리소스가 인터넷과 통신할 수 있게 해줍니다.
#
# 주요 특징:
# - VPC당 하나만 생성 가능
# - 퍼블릭 서브넷의 인바운드/아웃바운드 트래픽 허용
# - 비용 없음 (무료)
#
# 의존성:
# - VPC가 먼저 생성되어야 함 (vpc_id 참조)
# ==============================================================================
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id  # 위에서 생성한 VPC에 연결

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-igw"  # 리소스 이름: "eks-security-igw"
    }
  )
}

# ==============================================================================
# 3. Public 서브넷 생성
# ==============================================================================
# 퍼블릭 서브넷은 인터넷 게이트웨이를 통해 인터넷에 직접 접근할 수 있는 서브넷입니다.
# 
# count 메타 인수:
# - length(var.public_subnet_cidrs): 리스트의 길이만큼 리소스 생성
# - 예: ["10.0.1.0/24", "10.0.2.0/24"] → 2개의 서브넷 생성
# - count.index: 현재 반복의 인덱스 (0, 1, 2, ...)
#
# 주요 속성:
# - vpc_id: 이 서브넷이 속할 VPC
# - cidr_block: 서브넷의 IP 범위 (VPC CIDR 내부여야 함)
# - availability_zone: 가용 영역 (데이터 센터 위치)
# - map_public_ip_on_launch: 인스턴스 생성 시 자동으로 퍼블릭 IP 할당
#
# 사용 사례:
# - 로드 밸런서, 웹 서버, 배스천 호스트 등
# ==============================================================================
resource "aws_subnet" "public" {
  count = length(var.public_subnet_cidrs)  # 리스트 길이만큼 서브넷 생성

  vpc_id                  = aws_vpc.main.id                                    # VPC 연결
  cidr_block              = var.public_subnet_cidrs[count.index]              # 리스트의 각 CIDR 사용
  availability_zone       = data.aws_availability_zones.available.names[count.index]  # 가용 영역 자동 할당
  map_public_ip_on_launch = true  # 인스턴스 생성 시 퍼블릭 IP 자동 할당

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-public-subnet-${count.index + 1}"  # "eks-security-public-subnet-1"
      Type = "Public"  # 서브넷 타입 표시
    }
  )
}

# ==============================================================================
# 4. Private 서브넷 생성
# ==============================================================================
# 프라이빗 서브넷은 인터넷에 직접 접근할 수 없는 서브넷입니다.
# 보안이 중요한 리소스(데이터베이스, 애플리케이션 서버 등)에 사용됩니다.
#
# 주요 차이점:
# - map_public_ip_on_launch = false (기본값, 명시하지 않음)
# - 인터넷 게이트웨이에 직접 연결되지 않음
# - NAT Gateway를 통해서만 아웃바운드 인터넷 접근 가능
#
# 사용 사례:
# - 데이터베이스 서버 (RDS, Aurora)
# - 애플리케이션 서버 (보안 강화)
# - 캐시 서버 (ElastiCache)
# ==============================================================================
resource "aws_subnet" "private" {
  count = length(var.private_subnet_cidrs)  # 리스트 길이만큼 서브넷 생성

  vpc_id            = aws_vpc.main.id                                    # VPC 연결
  cidr_block        = var.private_subnet_cidrs[count.index]             # 리스트의 각 CIDR 사용
  availability_zone = data.aws_availability_zones.available.names[count.index]  # 가용 영역 자동 할당
  # map_public_ip_on_launch는 명시하지 않음 (기본값 false)

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-private-subnet-${count.index + 1}"  # "eks-security-private-subnet-1"
      Type = "Private"  # 서브넷 타입 표시
    }
  )
}

# ==============================================================================
# 5. Elastic IP (EIP) for NAT Gateway
# ==============================================================================
# Elastic IP는 고정된 퍼블릭 IP 주소입니다.
# NAT Gateway는 이 고정 IP를 사용하여 프라이빗 서브넷의 트래픽을 인터넷으로 전송합니다.
#
# 조건부 생성:
# - var.enable_nat_gateway ? length(...) : 0
#   → enable_nat_gateway가 true면 서브넷 개수만큼 생성, false면 0개 생성
#
# domain = "vpc":
# - VPC용 Elastic IP (EC2-Classic이 아닌 VPC에서 사용)
#
# depends_on:
# - 인터넷 게이트웨이가 먼저 생성되어야 함 (의존성 명시)
#
# 비용:
# - 할당만 하고 사용하지 않으면 시간당 비용 발생
# - NAT Gateway와 연결되어 사용 중이면 비용 없음
# ==============================================================================
resource "aws_eip" "nat" {
  count = var.enable_nat_gateway ? length(var.public_subnet_cidrs) : 0  # 조건부 생성

  domain     = "vpc"  # VPC용 Elastic IP
  depends_on = [aws_internet_gateway.main]  # 인터넷 게이트웨이 생성 후 생성

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-nat-eip-${count.index + 1}"  # "eks-security-nat-eip-1"
    }
  )
}

# ==============================================================================
# 6. NAT Gateway 생성
# ==============================================================================
# NAT (Network Address Translation) Gateway는 프라이빗 서브넷의 리소스가
# 인터넷에 아웃바운드 접근할 수 있게 해주는 관리형 서비스입니다.
#
# 작동 방식:
# 1. 프라이빗 서브넷의 리소스가 인터넷에 요청
# 2. NAT Gateway가 요청을 받아 Elastic IP로 변환
# 3. 인터넷으로 요청 전송
# 4. 응답을 받아 프라이빗 IP로 다시 변환하여 리소스에 전달
#
# 주요 특징:
# - 인바운드 트래픽은 불가능 (보안 강화)
# - 아웃바운드 트래픽만 가능 (패키지 업데이트, 외부 API 호출 등)
# - 관리형 서비스 (AWS가 자동으로 관리)
#
# 배치:
# - 퍼블릭 서브넷에 배치 (인터넷 게이트웨이 접근 필요)
# - 각 가용 영역(AZ)마다 하나씩 생성 권장 (고가용성)
#
# 비용:
# - 시간당 약 $0.045 + 데이터 전송 비용
# - 가용 영역당 하나씩 생성하므로 여러 개 생성 시 비용 증가
# ==============================================================================
resource "aws_nat_gateway" "main" {
  count = var.enable_nat_gateway ? length(var.public_subnet_cidrs) : 0  # 조건부 생성

  allocation_id = aws_eip.nat[count.index].id           # 위에서 생성한 Elastic IP 연결
  subnet_id     = aws_subnet.public[count.index].id      # 퍼블릭 서브넷에 배치

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-nat-gateway-${count.index + 1}"  # "eks-security-nat-gateway-1"
    }
  )

  depends_on = [aws_internet_gateway.main]  # 인터넷 게이트웨이 생성 후 생성
}

# ==============================================================================
# 7. Public Route Table (퍼블릭 라우트 테이블) 생성
# ==============================================================================
# 라우트 테이블은 네트워크 트래픽의 라우팅 규칙을 정의합니다.
# 퍼블릭 라우트 테이블은 모든 트래픽(0.0.0.0/0)을 인터넷 게이트웨이로 보냅니다.
#
# 라우트 규칙:
# - cidr_block = "0.0.0.0/0": 모든 트래픽 (기본 라우트)
# - gateway_id: 인터넷 게이트웨이로 라우팅
#
# 결과:
# - 퍼블릭 서브넷의 리소스 → 인터넷 게이트웨이 → 인터넷
# - 양방향 트래픽 가능 (인바운드/아웃바운드)
# ==============================================================================
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id  # VPC에 연결

  # 기본 라우트: 모든 트래픽을 인터넷 게이트웨이로 전송
  route {
    cidr_block = "0.0.0.0/0"                        # 모든 IP 주소 (인터넷 전체)
    gateway_id = aws_internet_gateway.main.id       # 인터넷 게이트웨이로 라우팅
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-public-rt"  # "eks-security-public-rt"
    }
  )
}

# ==============================================================================
# 8. Public Route Table Association (퍼블릭 라우트 테이블 연결)
# ==============================================================================
# 라우트 테이블과 서브넷을 연결합니다.
# 서브넷이 어떤 라우트 테이블을 사용할지 결정합니다.
#
# count 사용:
# - 퍼블릭 서브넷 개수만큼 연결 생성
# - 각 서브넷마다 라우트 테이블 연결 필요
#
# 참조:
# - aws_subnet.public[count.index].id: 각 퍼블릭 서브넷
# - aws_route_table.public.id: 위에서 생성한 퍼블릭 라우트 테이블
# ==============================================================================
resource "aws_route_table_association" "public" {
  count = length(var.public_subnet_cidrs)  # 퍼블릭 서브넷 개수만큼 생성

  subnet_id      = aws_subnet.public[count.index].id  # 각 퍼블릭 서브넷
  route_table_id = aws_route_table.public.id          # 퍼블릭 라우트 테이블
}

# ==============================================================================
# 9. Private Route Table (프라이빗 라우트 테이블) 생성
# ==============================================================================
# 프라이빗 라우트 테이블은 프라이빗 서브넷의 트래픽을 라우팅합니다.
#
# 동적 블록 (dynamic "route"):
# - 조건에 따라 라우트 규칙을 생성하거나 생성하지 않음
# - var.enable_nat_gateway가 true면 NAT Gateway로의 라우트 추가
# - false면 로컬 라우트만 (인터넷 접근 불가)
#
# count.index % length(...):
# - 모듈로 연산: NAT Gateway 개수로 나눈 나머지
# - 예: 3개의 프라이빗 서브넷, 2개의 NAT Gateway
#   → 서브넷 0 → NAT Gateway 0, 서브넷 1 → NAT Gateway 1, 서브넷 2 → NAT Gateway 0
#
# 결과:
# - enable_nat_gateway = true: 프라이빗 서브넷 → NAT Gateway → 인터넷 (아웃바운드만)
# - enable_nat_gateway = false: 프라이빗 서브넷 → 인터넷 접근 불가
# ==============================================================================
resource "aws_route_table" "private" {
  count = var.enable_nat_gateway ? length(var.private_subnet_cidrs) : length(var.private_subnet_cidrs)  # 항상 생성

  vpc_id = aws_vpc.main.id  # VPC에 연결

  # 동적 라우트 블록: NAT Gateway 활성화 시에만 라우트 규칙 추가
  dynamic "route" {
    for_each = var.enable_nat_gateway ? [1] : []  # true면 [1], false면 빈 리스트 []
    content {
      cidr_block     = "0.0.0.0/0"  # 모든 트래픽
      nat_gateway_id = aws_nat_gateway.main[count.index % length(aws_nat_gateway.main)].id  # NAT Gateway로 라우팅
    }
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-private-rt-${count.index + 1}"  # "eks-security-private-rt-1"
    }
  )
}

# ==============================================================================
# 10. Private Route Table Association (프라이빗 라우트 테이블 연결)
# ==============================================================================
# 프라이빗 서브넷과 프라이빗 라우트 테이블을 연결합니다.
#
# 참조:
# - aws_subnet.private[count.index].id: 각 프라이빗 서브넷
# - aws_route_table.private[count.index].id: 각 프라이빗 라우트 테이블
#   (서브넷과 라우트 테이블이 1:1로 매핑됨)
# ==============================================================================
resource "aws_route_table_association" "private" {
  count = length(var.private_subnet_cidrs)  # 프라이빗 서브넷 개수만큼 생성

  subnet_id      = aws_subnet.private[count.index].id      # 각 프라이빗 서브넷
  route_table_id = aws_route_table.private[count.index].id  # 각 프라이빗 라우트 테이블
}

# ==============================================================================
# 11. Availability Zones 데이터 소스
# ==============================================================================
# 데이터 소스(data source)는 이미 존재하는 AWS 리소스의 정보를 가져옵니다.
# 여기서는 현재 리전의 사용 가능한 가용 영역 목록을 가져옵니다.
#
# 가용 영역(AZ):
# - AWS 리전 내의 데이터 센터 위치
# - 예: ap-northeast-2a, ap-northeast-2b, ap-northeast-2c
# - 고가용성을 위해 여러 AZ에 리소스 분산 배치
#
# 사용 방법:
# - data.aws_availability_zones.available.names: AZ 이름 리스트
# - 예: ["ap-northeast-2a", "ap-northeast-2b", "ap-northeast-2c"]
#
# state = "available":
# - 현재 사용 가능한 AZ만 가져옴
# ==============================================================================
data "aws_availability_zones" "available" {
  state = "available"  # 사용 가능한 가용 영역만 조회
}
