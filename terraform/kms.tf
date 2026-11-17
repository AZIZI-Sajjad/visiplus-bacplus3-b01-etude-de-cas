# Identité du compte AWS en cours, pour construire l'ARN root sans écrire l'ID en dur.
data "aws_caller_identity" "aws_caller_identity_ent" {}

# Clé KMS du projet : chiffre le bucket S3 et les disques EBS de l'EC2.
# La clé change automatiquement chaque année et reste récupérable 20 jours après suppression.
resource "aws_kms_key" "aws_kms_key_ent" {
  description             = "Symmetric encryption KMS key"
  enable_key_rotation     = true
  deletion_window_in_days = 20

  policy = jsonencode({
    Version = "2012-10-17"
    Id      = "key-default-1"
    Statement = [
      # Le compte AWS garde le contrôle total de la clé, ce qui évite de la rendre inutilisable.
      {
        Sid    = "Enable IAM User Permissions"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.aws_caller_identity_ent.account_id}:root"
        },
        Action   = "kms:*"
        Resource = "*"
      },
      # CloudFront peut utiliser la clé pour lire les fichiers chiffrés du bucket,
      # mais uniquement pour cette distribution.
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