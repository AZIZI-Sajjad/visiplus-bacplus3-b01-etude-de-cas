# Adresse du site publié par CloudFront (ex : d1234abcd.cloudfront.net), à ouvrir en HTTPS.
output "output_cloudfront_url" {
  value = aws_cloudfront_distribution.website.domain_name
}

# Adresse IP fixe de l'EC2, utilisée pour se connecter en SSH et pour les tests.
output "output_ec2_eip" {
  value = aws_eip.eip_ec2.public_ip
}

# Nom du bucket S3 qui contient les fichiers du site.
output "output_bucket_name" {
  value = aws_s3_bucket.aws_s3_bucket_ent.bucket
}