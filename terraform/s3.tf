# Bucket S3 qui stocke les fichiers du site. Son nom est unique dans le monde,
# et force_destroy permet de le supprimer au destroy même s'il contient encore des fichiers.
resource "aws_s3_bucket" "aws_s3_bucket_ent" {
  bucket        = local.lcl_s3_bucket_name
  force_destroy = true

  tags = {
    Name        = local.lcl_s3_bucket_name
    Environment = var.var_environment
  }
}

# Bloque tout accès public au bucket : seul CloudFront pourra lire les fichiers,
# grâce à la bucket policy plus bas.
resource "aws_s3_bucket_public_access_block" "aws_s3_bucket_public_access_block_ent" {
  bucket                  = aws_s3_bucket.aws_s3_bucket_ent.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Chiffre par défaut tous les fichiers du bucket avec la clé KMS du projet.
resource "aws_s3_bucket_server_side_encryption_configuration" "encrypt_s3_bucket" {
  bucket = aws_s3_bucket.aws_s3_bucket_ent.id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.aws_kms_key_ent.arn
      sse_algorithm     = "aws:kms"
    }
  }
}

# Garde les anciennes versions de chaque fichier : un fichier écrasé ou supprimé
# par erreur reste récupérable.
resource "aws_s3_bucket_versioning" "aws_s3_bucket_versioning_ent" {
  bucket = aws_s3_bucket.aws_s3_bucket_ent.id
  versioning_configuration {
    status = "Enabled"
  }
}

# Envoie tous les fichiers du dossier du site dans le bucket, avec le bon type MIME.
# Le chiffrement doit être actif avant l'envoi, d'où le depends_on.
resource "aws_s3_object" "site_files" {
  depends_on   = [aws_s3_bucket_server_side_encryption_configuration.encrypt_s3_bucket]
  for_each     = fileset(var.var_file_index_html, "**")
  bucket       = aws_s3_bucket.aws_s3_bucket_ent.id
  key          = each.value
  source       = "${var.var_file_index_html}/${each.value}"
  source_hash  = filemd5("${var.var_file_index_html}/${each.value}")
  content_type = lookup(local.mime_types, lower(regex("\\.([^.]+)$", each.value)[0]), "application/octet-stream")
}

# Autorise uniquement la distribution CloudFront du projet à lire les fichiers du bucket.
resource "aws_s3_bucket_policy" "aws_s3_bucket_policy_ent" {
  bucket = aws_s3_bucket.aws_s3_bucket_ent.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AllowCloudFrontRead"
        Effect    = "Allow"
        Principal = { Service = "cloudfront.amazonaws.com" }
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.aws_s3_bucket_ent.arn}/*"
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = aws_cloudfront_distribution.website.arn
          }
        }
      },
      {
        Sid       = "AllowCloudFrontServicePrincipalReadOnly"
        Effect    = "Allow"
        Principal = { Service = "cloudfront.amazonaws.com" }
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.aws_s3_bucket_ent.arn}/*"
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = aws_cloudfront_distribution.website.arn
          }
        }
      }
    ]
  })
}