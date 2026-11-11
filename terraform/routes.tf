# resource "aws_route_table" "public_rt" {
#   vpc_id = aws_vpc.main.id
#   route {
#     cidr_block = "0.0.0.0/0"
#     # Liaison vers l'IGW
#     gateway_id = aws_internet_gateway.internet_gw.id
#   }
# }

# resource "aws_route_table_association" "public_assoc" {
#   subnet_id      = aws_subnet.public.id
#   route_table_id = aws_route_table.public_rt.id
# }
