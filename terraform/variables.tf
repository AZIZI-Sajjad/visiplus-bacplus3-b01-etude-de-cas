############## Variables without locals

# cdn : Crrate variable manage_by
variable "var_manage_by" {
  type        = string
  description = "Manage By"
  default     = "saz-terraform"
}

# s3 : Crrate variable file-index-html
variable "var_file_index_html" {
  type        = string
  description = "Site files Location"
  default     = "../files/site/"
}

# cdn s3 ec2 : Crrate variable environment
variable "var_environment" {
  type        = string
  description = "prod"
}

# Connexion à AWS : Crrate variable access_key
variable "var_access_key" {
  type        = string
  description = "Access Key"
}

# Connexion à AWS : Crrate variable secret_key
variable "var_secret_key" {
  type        = string
  description = "Secret Key"
}

# Provier : Crrate variable aws_region
variable "var_aws_region" {
  type        = string
  description = "AWS Region"
  default     = "eu-west-3"
}

# Crrate variable saz_ip
variable "var_saz_ip" {
  type        = string
  description = "My IP Adresse for SSH"
  default     = ""
}

# Crrate variable https_port
variable "var_https_port" {
  type        = string
  description = "HTTPS port 443"
  default     = "443"
}

# Crrate variable cidr_block
variable "var_cidr_block" {
  type        = string
  description = "VPC cidr_block - cidr_block: 10.0.0.0/16 # OBLIGATOIRE (Plage privée globale)"
  default     = "10.0.0.0/16"
}

# # Crrate variable key_user_arns
# variable "var_key_user_arns" {
#   type        = string
#   description = ""
# }

# # Crrate variable key_admin_arns
# variable "var_key_admin_arns" {
#   type        = string
#   description = ""
# }
############## Variables appended by locals
# Crrate variable cloudfront_oac_n  me
variable "var_cloudfront_oac_name" {
  type        = string
  description = "cloudfront OAC Name, appended by locals."
  default     = "cloudfront-oac"
}

# Crrate variable s3_bucket_name
variable "var_s3_bucket_name" {
  type        = string
  description = "S3 Bucket Name, appended by locals."
  default     = "s3"
}

# Crrate variable customer_name
variable "var_customer_name" {
  type        = string
  description = "Base Customer Name, appended by locals."
  default     = "MediTrack"
}

# Crrate variable vpc_name
variable "var_vpc_name" {
  type        = string
  description = "Base VPC Name, appended by locals."
  default     = "VPC"
}

# Crrate variable ec2_name
variable "var_ec2_name" {
  type        = string
  description = "EC2 Name, appended by locals."
  default     = "EC2"
}

# Crrate variable key_name
variable "var_key_name" {
  type        = string
  description = "Key Name"
  default     = "aws-ci-cd-deploy"
}

# Crrate variable ec2_hostname
variable "var_ec2_hostname" {
  type        = string
  description = "Key Name, appended by locals."
  default     = "ec2"
}

# Crrate variable internetGateway_name
variable "var_internetGateway_name" {
  type        = string
  description = "Internet Gateway, appended by locals."
  default     = "internetGateway"
}




