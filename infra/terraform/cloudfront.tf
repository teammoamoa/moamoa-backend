# ──────────────────────────────────────
# CloudFront VPC Origin
# ──────────────────────────────────────

resource "aws_cloudfront_vpc_origin" "main" {
  vpc_origin_endpoint_config {
    name                   = "${local.name_prefix}-vpc-origin"
    arn                    = aws_instance.main.arn
    http_port              = var.app_port
    https_port             = 443
    origin_protocol_policy = "http-only"

    origin_ssl_protocols {
      items    = ["TLSv1.2"]
      quantity = 1
    }
  }

  lifecycle {
    create_before_destroy = true
  }

  tags = local.common_tags
}

# ──────────────────────────────────────
# CloudFront Distribution
# ──────────────────────────────────────

resource "aws_cloudfront_distribution" "main" {
  enabled     = true
  comment     = "${local.name_prefix} API distribution"
  price_class = "PriceClass_200"

  origin {
    domain_name = aws_instance.main.private_dns
    origin_id   = "vpc-origin"

    vpc_origin_config {
      vpc_origin_id = aws_cloudfront_vpc_origin.main.id
    }
  }

  default_cache_behavior {
    allowed_methods  = ["DELETE", "GET", "HEAD", "OPTIONS", "PATCH", "POST", "PUT"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "vpc-origin"

    viewer_protocol_policy = "redirect-to-https"

    # AWS managed policies: CachingDisabled + AllViewer
    cache_policy_id          = "4135ea2d-6df8-44a3-9df3-4b5a84be39ad"
    origin_request_policy_id = "216adef6-5c7f-47e4-b989-5492eafa07d3"
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-cdn"
  })
}
