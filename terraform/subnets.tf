# resource "aws_subnet" "public" {
#   vpc_id                  = aws_vpc.main.id # OBLIGATOIRE
#   cidr_block              = "10.0.1.0/24"   # OBLIGATOIRE (Découpage interne privé)
#   map_public_ip_on_launch = true            # OBLIGATOIRE pour rendre le subnet public (IP publique auto)
#   availability_zone = "eu-west-3a"
# }