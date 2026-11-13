resource "aws_internet_gateway" "internet_gw" {
  # OBLIGATOIRE pour l'accès internet
  vpc_id = aws_vpc.aws_vpc_ent.id

  tags = {
    Name = local.lcl_internetGateway_name
  }
}
#