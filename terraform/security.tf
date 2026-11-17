# Pare-feu de l'EC2 : n'accepte que les connexions venant de mon IP d'administration,
# et laisse le serveur sortir librement vers Internet.
resource "aws_security_group" "sg_ec2_web_ssh" {
  name        = var.var_ec2_hostname
  description = "Allow SSH from ${var.var_saz_ip} and HTTPS (TCP ${var.var_http_port}) from CloudFront only, allow all outbound"
  vpc_id      = aws_vpc.aws_vpc_ent.id

  # SSH (port 22) ouvert uniquement depuis mon IP publique, pour Ansible et l'administration.
  ingress {
    description = "Allow SSH (TCP 22) from ${var.var_saz_ip} only"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.var_saz_ip]
  }

  # Port web (var_http_port) ouvert uniquement depuis mon IP publique,
  # pour vérifier que le site répond sur l'EC2.
  ingress {
    description = "Allow HTTPS (TCP ${var.var_http_port}) from CloudFront prefix list only"
    from_port   = var.var_http_port
    to_port     = var.var_http_port
    protocol    = "tcp"
    cidr_blocks = [var.var_saz_ip]
  }

  # Tout le trafic sortant est autorisé (mises à jour, paquets apt…).
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}