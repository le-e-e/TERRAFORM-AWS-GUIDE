# ==============================================================================
# CloudFront 모듈 - CDN 서비스
# ==============================================================================
# Amazon CloudFront는 글로벌 콘텐츠 전송 네트워크(CDN)입니다.
# 사용 사례: 정적 웹사이트, 동적 콘텐츠 가속, 비디오 스트리밍
# ==============================================================================

resource "aws_cloudfront_distribution" "main" {
  enabled = var.enabled

  origin {
    domain_name = var.origin_domain_name
    origin_id   = "${var.project_name}-origin"

    # S3 버킷용
    # s3_origin_config {
    #   origin_access_identity = aws_cloudfront_origin_access_identity.main.cloudfront_access_identity_path
    # }
  }

  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "${var.project_name}-origin"
    viewer_protocol_policy = "redirect-to-https"
    min_ttl          = 0
    default_ttl      = 3600
    max_ttl          = 86400
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }

  tags = merge(var.tags, { Name = "${var.project_name}-cloudfront", Type = "CloudFront" })
}

output "distribution_id" { value = aws_cloudfront_distribution.main.id }
output "domain_name" { value = aws_cloudfront_distribution.main.domain_name }

