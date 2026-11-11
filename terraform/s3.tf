# Créer le bucket (nom unique au niveau mondial)
resource "aws_s3_bucket" "aws_s3_bucket_ent" {
  bucket = local.lcl_s3_bucket_name #"aws-s3-bucket-ent"

  tags = {
    Name        = local.lcl_s3_bucket_name
    Environment = var.var_environment
  }
}

# Bloquer tout accès public au bucket
resource "aws_s3_bucket_public_access_block" "aws_s3_bucket_public_access_block_ent" {
  bucket = aws_s3_bucket.aws_s3_bucket_ent.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Activer le chiffrement du bucket (SSE-S3 ou ta clé KMS)
resource "aws_s3_bucket_server_side_encryption_configuration" "example" {
  bucket = aws_s3_bucket.aws_s3_bucket_ent.id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.aws_caller_identity_ent_ent.arn
      sse_algorithm     = "aws:kms"
    }
  }
}

# Activer le versioning (optionnel, mais utile à valoriser pour la question 5)
resource "aws_s3_bucket_versioning" "aws_s3_bucket_versioning_ent" {
  # bucket = aws_s3_bucket.example.id
  bucket = aws_s3_bucket.aws_s3_bucket_ent.id
  versioning_configuration {
    status = "Enabled"
  }
}

# Prévoir l'upload des fichiers du site (`index.html`, CSS, images) avec le bon `content_type`
resource "aws_s3_object" "site_files" {
  for_each = fileset(var.var_file_index_html, "**")
  bucket     = aws_s3_bucket.aws_s3_bucket_ent.id
  key        = each.value
  source       = "${var.var_file_index_html}/${each.value}"
  source_hash  = filemd5("${var.var_file_index_html}/${each.value}")
  # AVEC LOCALS
  content_type = lookup(local.mime_types, lower(regex("\\.([^.]+)$", each.value)[0]), "application/octet-stream")
  # SANS LOCALS
  # content_type = "text/html"
}