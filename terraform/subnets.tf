resource "aws_subnet" "public" {
  # OBLIGATOIRE
  vpc_id = aws_vpc.aws_vpc_ent.id

  # OBLIGATOIRE (Découpage interne privé)
  cidr_block = var.var_subnet_cidr_block

  # OBLIGATOIRE pour rendre le subnet public (IP publique auto)
  map_public_ip_on_launch = true

  availability_zone = var.var_availability_zone

}