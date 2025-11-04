# ==============================================================================
# EKS 모듈 - 관리형 Kubernetes 서비스
# ==============================================================================
# Amazon EKS (Elastic Kubernetes Service)는 관리형 Kubernetes 서비스입니다.
#
# EKS 특징:
# - 완전 관리형: Kubernetes 컨트롤 플레인 자동 관리
# - Kubernetes 호환: 표준 Kubernetes API 사용
# - 고가용성: 여러 가용 영역에 컨트롤 플레인 분산
# - 자동 업데이트: Kubernetes 버전 자동 업데이트
#
# EKS 구성 요소:
# - 클러스터: Kubernetes 컨트롤 플레인
# - 노드 그룹: 워커 노드 (EC2 인스턴스)
# - Fargate: 서버리스 노드 (선택사항)
#
# EKS 사용 사례:
# - 컨테이너 오케스트레이션
# - 마이크로서비스
# - CI/CD 파이프라인
# - 하이브리드 클라우드
#
# 주의사항:
# - EKS는 매우 복잡한 서비스입니다
# - 실제 운영 환경에서는 추가 구성이 많이 필요합니다
# - 이 예제는 기본 구조만 보여줍니다
# ==============================================================================

# ==============================================================================
# 1. EKS 클러스터 IAM 역할
# ==============================================================================
# EKS 클러스터가 다른 AWS 서비스에 접근하기 위한 역할입니다.
# ==============================================================================
resource "aws_iam_role" "eks_cluster" {
  name = "${var.project_name}-eks-cluster-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "eks.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-eks-cluster-role"
      Type = "IAMRole"
    }
  )
}

resource "aws_iam_role_policy_attachment" "eks_cluster_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  role       = aws_iam_role.eks_cluster.name
}

# ==============================================================================
# 2. EKS 클러스터 생성
# ==============================================================================
# EKS 클러스터는 Kubernetes 컨트롤 플레인입니다.
#
# 주요 설정:
# - Kubernetes 버전
# - 네트워크 설정 (서브넷, 보안 그룹)
# - 로깅 설정
# - 암호화 설정
# ==============================================================================
resource "aws_eks_cluster" "main" {
  name     = "${var.project_name}-${var.cluster_name}"
  role_arn = aws_iam_role.eks_cluster.arn
  version  = var.cluster_version

  vpc_config {
    subnet_ids              = var.subnet_ids
    security_group_ids      = var.security_group_ids
    endpoint_private_access = true  # 프라이빗 엔드포인트 접근
    endpoint_public_access  = true  # 퍼블릭 엔드포인트 접근
  }

  # 클러스터 로깅
  enabled_cluster_log_types = var.enabled_cluster_log_types

  # 암호화 설정
  encryption_config {
    provider {
      key_arn = aws_kms_key.eks.arn
    }
    resources = ["secrets"]
  }

  depends_on = [
    aws_iam_role_policy_attachment.eks_cluster_policy,
    aws_cloudwatch_log_group.eks
  ]

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.cluster_name}"
      Type = "EKSCluster"
    }
  )
}

# ==============================================================================
# 3. KMS 키 생성 (EKS 암호화용)
# ==============================================================================
resource "aws_kms_key" "eks" {
  description             = "EKS 클러스터 암호화 키"
  deletion_window_in_days = 7

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-eks-kms-key"
      Type = "KMS"
    }
  )
}

resource "aws_kms_alias" "eks" {
  name          = "alias/${var.project_name}-eks"
  target_key_id = aws_kms_key.eks.key_id
}

# ==============================================================================
# 4. CloudWatch Logs 그룹 생성
# ==============================================================================
resource "aws_cloudwatch_log_group" "eks" {
  name              = "/aws/eks/${var.project_name}-${var.cluster_name}/cluster"
  retention_in_days = 7

  tags = merge(
    var.tags,
    {
      Name = "/aws/eks/${var.project_name}-${var.cluster_name}/cluster"
      Type = "CloudWatchLogs"
    }
  )
}

# ==============================================================================
# 5. EKS 노드 그룹 IAM 역할 (선택사항 - 노드 그룹 사용 시)
# ==============================================================================
# 노드 그룹은 EC2 인스턴스에서 실행되는 워커 노드입니다.
# 실제 운영 환경에서는 별도로 노드 그룹을 생성해야 합니다.
# ==============================================================================
# resource "aws_iam_role" "eks_node_group" {
#   name = "${var.project_name}-eks-node-group-role"
# 
#   assume_role_policy = jsonencode({
#     Version = "2012-10-17"
#     Statement = [
#       {
#         Action = "sts:AssumeRole"
#         Effect = "Allow"
#         Principal = {
#           Service = "ec2.amazonaws.com"
#         }
#       }
#     ]
#   })
# }
# 
# resource "aws_iam_role_policy_attachment" "eks_worker_node_policy" {
#   policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
#   role       = aws_iam_role.eks_node_group.name
# }
# 
# resource "aws_iam_role_policy_attachment" "eks_cni_policy" {
#   policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
#   role       = aws_iam_role.eks_node_group.name
# }
# 
# resource "aws_iam_role_policy_attachment" "eks_container_registry_policy" {
#   policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
#   role       = aws_iam_role.eks_node_group.name
# }

