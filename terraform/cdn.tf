resource "aws_cloudfront_origin_access_control" "aws_cloudfront_origin_access_control_ent" {
  name                              = local.lcl_cloudfront_oac_name
  description                       = "${var.var_cloudfront_oac_name} Policy"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_distribution" "website" {
  origin {
    # domain_name              = aws_s3_bucket.website.bucket_regional_domain_name
    # domain_name              = aws_s3_bucket.aws_s3_bucket_ent
    domain_name = aws_s3_bucket.aws_s3_bucket_ent.bucket_regional_domain_name
    # origin_id                = "S3-website"
    origin_id = local.lcl_s3_bucket_name
    # origin_access_control_id = aws_cloudfront_origin_access_control.website.id
    origin_access_control_id = aws_cloudfront_origin_access_control.aws_cloudfront_origin_access_control_ent.id
  }

  enabled             = true
  is_ipv6_enabled     = true
  default_root_object = "index.html"
  comment             = "CloudFront distribution for website"

  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD", "OPTIONS"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = local.lcl_s3_bucket_name

    # AWS managed CachingOptimized policy
    cache_policy_id = "658327ea-f89d-4fab-a63d-7e88639e58f6"

    viewer_protocol_policy = "redirect-to-https"
    compress               = true
  }

  # Custom error response for SPAs
  custom_error_response {
    error_code = 403
    # response_code      = 200
    # response_page_path = "/index.html"
  }

  custom_error_response {
    error_code = 404
    # response_code      = 200
    # response_page_path = "/index.html"
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }

  tags = {
    Environment = var.var_environment
    ManagedBy   = var.var_manage_by
  }
}