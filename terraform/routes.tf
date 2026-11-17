# Table de routage principale du VPC, reprise par Terraform : elle envoie tout le trafic
# vers Internet (0.0.0.0/0) par la passerelle Internet.
resource "aws_default_route_table" "default" {
  default_route_table_id = aws_vpc.aws_vpc_ent.default_route_table_id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.internet_gw.id
  }

  tags = {
    Name = local.lcl_routing_table_name
  }
}