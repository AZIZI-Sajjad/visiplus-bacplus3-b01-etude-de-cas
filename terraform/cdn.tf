aws_cloudfront_distribution.websiteaws_cloudfront_distribution.website# Identité qui permet à CloudFront de lire le bucket S3 privé,
# en signant chaque requête (SigV4) au lieu de rendre le bucket public.
resource "aws_cloudfront_origin_access_control" "aws_cloudfront_origin_access_control_ent" {
  name                              = local.lcl_cloudfront_oac_name
  description                       = "${var.var_cloudfront_oac_name} Policy"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# Distribution CloudFront : point d'entrée public du site, servi en HTTPS
# depuis le bucket S3, avec le certificat fourni par CloudFront.
resource "aws_cloudfront_distribution" "website" {
  # Origine : le bucket S3 du site, joint par son endpoint régional via l'OAC.
  origin {
    domain_name              = aws_s3_bucket.aws_s3_bucket_ent.bucket_regional_domain_name
    origin_id                = local.lcl_s3_bucket_name
    origin_access_control_id = aws_cloudfront_origin_access_control.aws_cloudfront_origin_access_control_ent.id
  }

  # Distribution active, accessible en IPv6, qui affiche index.html à la racine.
  enabled             = true
  is_ipv6_enabled     = false
  default_root_object = "index.html"
  comment             = "CloudFront distribution for website"

  # Comportement par défaut : lecture seule, cache optimisé et redirection HTTP vers HTTPS.
  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD", "OPTIONS"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = local.lcl_s3_bucket_name

    # Politique de cache gérée par AWS : CachingOptimized.
    cache_policy_id = "658327ea-f89d-4fab-a63d-7e88639e58f6"

    viewer_protocol_policy = "redirect-to-https"
    compress               = true
  }

  # Les erreurs 403 et 404 sont renvoyées telles quelles au visiteur,
  # sans redirection vers index.html.
  custom_error_response {
    error_code = 403
  }

  custom_error_response {
    error_code = 404
  }

  # Aucune restriction géographique : le site est accessible depuis tous les pays.
  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  # Certificat HTTPS par défaut de CloudFront (*.cloudfront.net), sans domaine personnalisé.
  viewer_certificate {
    cloudfront_default_certificate = true
  }

  tags = {
    Environment = var.var_environment
    ManagedBy   = var.var_manage_by
  }
}
