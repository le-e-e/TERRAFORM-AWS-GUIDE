# ==============================================================================
# CodePipeline 모듈 - CI/CD 파이프라인
# ==============================================================================
# AWS CodePipeline은 소프트웨어 릴리스 프로세스를 자동화합니다.
#
# CodePipeline 특징:
# - 완전 관리형 CI/CD 서비스
# - 여러 스테이지 구성 가능
# - 다양한 소스 통합 (GitHub, S3, CodeCommit)
# - 자동 배포
#
# CodePipeline 스테이지:
# - Source: 소스 코드 가져오기
# - Build: 빌드 및 테스트
# - Deploy: 배포
#
# CodePipeline 사용 사례:
# - 자동화된 배포 파이프라인
# - CI/CD 구현
# - 다중 환경 배포
# - 코드 품질 검사
#
# CodePipeline 비용:
# - 활성 파이프라인: 월 $1
# - 액션 실행: 실행당 $0.002
# ==============================================================================

resource "aws_codepipeline" "main" {
  name     = "${var.project_name}-${var.pipeline_name}"
  role_arn = aws_iam_role.codepipeline.arn

  artifact_store {
    location = aws_s3_bucket.artifacts.bucket
    type     = "S3"
  }

  # Source 스테이지
  stage {
    name = "Source"

    action {
      name             = "Source"
      category         = "Source"
      owner            = "AWS"
      provider         = "S3"
      version          = "1"
      output_artifacts = ["source_output"]

      configuration = {
        S3Bucket    = var.source_bucket
        S3ObjectKey = var.source_key
      }
    }
  }

  # Build 스테이지
  stage {
    name = "Build"

    action {
      name             = "Build"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      input_artifacts  = ["source_output"]
      output_artifacts = ["build_output"]
      version          = "1"

      configuration = {
        ProjectName = var.codebuild_project_name
      }
    }
  }

  # Deploy 스테이지 (선택사항)
  # stage {
  #   name = "Deploy"
  #
  #   action {
  #     name            = "Deploy"
  #     category        = "Deploy"
  #     owner           = "AWS"
  #     provider        = "S3"
  #     input_artifacts = ["build_output"]
  #     version         = "1"
  #
  #     configuration = {
  #       BucketName = aws_s3_bucket.deployment.bucket
  #       Extract    = "true"
  #     }
  #   }
  # }

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-${var.pipeline_name}"
      Type = "CodePipeline"
    }
  )
}

resource "aws_s3_bucket" "artifacts" {
  bucket = "${var.project_name}-codepipeline-artifacts"

  tags = merge(var.tags, { Name = "${var.project_name}-codepipeline-artifacts", Type = "S3" })
}

resource "aws_iam_role" "codepipeline" {
  name = "${var.project_name}-codepipeline-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "codepipeline.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy" "codepipeline" {
  role = aws_iam_role.codepipeline.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:GetObjectVersion",
          "s3:PutObject"
        ]
        Resource = [
          "${aws_s3_bucket.artifacts.arn}/*",
          "arn:aws:s3:::${var.source_bucket}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "codebuild:BatchGetBuilds",
          "codebuild:StartBuild"
        ]
        Resource = "*"
      }
    ]
  })
}

output "pipeline_name" { value = aws_codepipeline.main.name }
output "pipeline_arn" { value = aws_codepipeline.main.arn }

