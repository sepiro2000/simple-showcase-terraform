resource "aws_cloudfront_distribution" "frontend_distribution" {
  enabled             = true
  default_root_object = "index.html"

  origin {
    domain_name              = aws_s3_bucket.simple_showcase_frontend_bucket.bucket_regional_domain_name
    origin_id                = "simple-showcase-frontend-bucket-origin"
    origin_access_control_id = aws_cloudfront_origin_access_control.simple_showcase_frontend_bucket_oac.id
  }

  aliases = ["app.simple-showcase.shop"]

  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "simple-showcase-frontend-bucket-origin"

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }

    viewer_protocol_policy = "redirect-to-https"
    min_ttl                = 0
    default_ttl            = 3600
    max_ttl                = 86400
  }

  # SPA를 위한 403 에러 처리
  custom_error_response {
    error_code         = 403
    response_code      = "200"
    response_page_path = "/index.html"
  }

  # SPA를 위한 404 에러 처리
  custom_error_response {
    error_code         = 404
    response_code      = "200"
    response_page_path = "/index.html"
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn      = data.aws_acm_certificate.certificate_for_cf.arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }
}


# OAC 리소스 생성
resource "aws_cloudfront_origin_access_control" "simple_showcase_frontend_bucket_oac" {
  name                              = "simple-showcase-frontend-bucket-oac"
  description                       = "origin-access-control-for-simple-showcase-frontend-bucket"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"

  lifecycle {
    create_before_destroy = true
  }
}
