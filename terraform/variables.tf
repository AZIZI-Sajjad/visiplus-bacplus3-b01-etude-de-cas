############## Variables without locals

# Crrate variable access_key
variable "access_key" {
  type        = string
  description = "Access Key"
}

# Crrate variable secret_key
variable "secret_key" {
  type        = string
  description = "Secret Key"
}

# Crrate variable aws_region
variable "aws_region" {
  type        = string
  description = "AWS Region"
  default     = "eu-west-3"
}

# Crrate variable saz_ip
variable "saz_ip" {
  type        = string
  description = "My IP Adresse for SSH"
  default     = ""
}

# Crrate variable https_port
variable "https_port" {
  type        = string
  description = "HTTPS port 443"
  default     = "443"
}

# Crrate variable cidr_block
variable "cidr_block" {
  type        = string
  description = "VPC cidr_block - cidr_block: 10.0.0.0/16 # OBLIGATOIRE (Plage privée globale)"
  default     = "10.0.0.0/16"
}

############## Variables appended by locals
# Crrate variable customer_name
variable "customer_name" {
  type        = string
  description = "Base Customer Name, appended by locals."
  default     = "MediTrack"
}

# Crrate variable vpc_name
variable "vpc_name" {
  type        = string
  description = "Base VPC Name, appended by locals."
  default     = "VPC"
}

# Crrate variable ec2_name
variable "ec2_name" {
  type        = string
  description = "EC2 Name, appended by locals."
  default     = "EC2"
}

# Crrate variable key_name
variable "key_name" {
  type        = string
  description = "Key Name"
  default     = "aws-ci-cd-deploy"
}

# Crrate variable ec2_hostname
variable "ec2_hostname" {
  type        = string
  description = "Key Name, appended by locals."
  default     = "ec2"
}

# Crrate variable internetGateway_name
variable "internetGateway_name" {
  type        = string
  description = "Internet Gateway, appended by locals."
  default     = "internetGateway"
}


