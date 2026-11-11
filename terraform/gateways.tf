# resource "aws_internet_gateway" "internet_gw" {
#   # OBLIGATOIRE pour l'accès internet
#   vpc_id = aws_vpc.main.id

#   tags = {
#     Name = local.internetGateway_name
#   }
# }