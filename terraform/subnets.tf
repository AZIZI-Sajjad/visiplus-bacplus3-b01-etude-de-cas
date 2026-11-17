# Subnet public du VPC, où se trouve l'EC2. Chaque instance qui y démarre reçoit
# automatiquement une IP publique, et la route vers Internet passe par la table principale.
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.aws_vpc_ent.id
  cidr_block              = var.var_subnet_cidr_block
  map_public_ip_on_launch = true
  availability_zone       = var.var_availability_zone
}