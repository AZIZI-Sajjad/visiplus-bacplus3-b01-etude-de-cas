# Passerelle Internet rattachée au VPC : sans elle, aucune ressource du VPC
# ne peut joindre Internet ni être jointe depuis Internet.
resource "aws_internet_gateway" "internet_gw" {
  vpc_id = aws_vpc.aws_vpc_ent.id

  tags = {
    Name = local.lcl_internetGateway_name
  }
}