# Réseau privé du projet (VPC). Le DNS est activé pour que les instances reçoivent
# un nom DNS public (ec2-x-x-x-x.eu-west-3.compute.amazonaws.com) en plus de leur IP.
resource "aws_vpc" "aws_vpc_ent" {
  cidr_block           = var.var_cidr_block
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = local.lcl_vpc_name
  }
}