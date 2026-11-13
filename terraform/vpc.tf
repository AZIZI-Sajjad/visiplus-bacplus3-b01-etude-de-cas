# Create a VPC
resource "aws_vpc" "aws_vpc_ent" {
  # cidr_block           = "10.0.0.0/16" # OBLIGATOIRE (Plage privée globale)
  cidr_block = var.var_cidr_block

  enable_dns_support = true

  # C'est obligatoire pour pourvoir mettre le VPS EC2 en origine (Cible) de CloudFront
  enable_dns_hostnames = true

  tags = {
    Name = local.lcl_vpc_name
  }

}
