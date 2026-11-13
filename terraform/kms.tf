# Créer la Clé KMS: 
data "aws_caller_identity" "aws_caller_identity_ent" {}

resource "aws_kms_key" "aws_kms_key_ent" {
  description             = "Symmetric encryption KMS key"
  enable_key_rotation     = true
  deletion_window_in_days = 20
  policy = jsonencode({
    Version = "2012-10-17"
    Id      = "key-default-1"
    Statement = [
      {
        Sid    = "Enable IAM User Permissions"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.aws_caller_identity_ent.account_id}:root"
        },
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid       = "AllowCloudFrontServicePrincipalDecrypt"
        Effect    = "Allow"
        Principal = { Service = "cloudfront.amazonaws.com" }
        Action = [
          "kms:Decrypt",
        "kms:Encrypt"],
        Resource = "*"
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = aws_cloudfront_distribution.website.arn
          }
        }
      }
    ]
  })
}
#