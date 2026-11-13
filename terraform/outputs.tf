# URL CloudFront
output "output_cloudfront_url" {
  value = aws_cloudfront_distribution.website.domain_name
}

# IP publique (EIP) de l'EC2 
output "output_ec2_eip" {
  value = aws_eip.eip_ec2.public_ip
}

# Nom du bucket
output "output_bucket_name" {
  value = aws_s3_bucket.aws_s3_bucket_ent.bucket
}
