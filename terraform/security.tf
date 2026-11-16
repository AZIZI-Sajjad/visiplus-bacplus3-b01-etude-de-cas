# Création du security group du serveur applicatif
resource "aws_security_group" "sg_ec2_web_ssh" {
  # Nom du security group
  name = var.var_ec2_hostname

  # Description du security group
  description = "Allow SSH from ${var.var_saz_ip} and HTTPS (TCP ${var.var_http_port}) from CloudFront only, allow all outbound"

  # Association au VPC par défaut
  vpc_id = aws_vpc.aws_vpc_ent.id

  # Autoriser SSH depuis n'importe quelle IP
  ingress {
    # Description de la règle
    description = "Allow SSH (TCP 22) from ${var.var_saz_ip} only"

    # Port source
    from_port = 22

    # Port destination
    to_port = 22

    # Protocole utilisé
    protocol = "tcp"

    # Autoriser uniquement depuis mon IP Publique
    cidr_blocks = [var.var_saz_ip]
  }

  # Autoriser port https (port TCP ${var.var_http_port}) depuis n'importe quelle IP
  ingress {
    # Description de la règle
    description = "Allow HTTPS (TCP ${var.var_http_port}) from CloudFront prefix list only"

    # Port source
    from_port = var.var_http_port

    # Port destination
    to_port = var.var_http_port

    # Protocole utilisé
    protocol = "tcp"

    # Autoriser uniquement depuis mon IP Publique
    # prefix_list_ids = [data.aws_ec2_managed_prefix_list.cloudfront.id]
    cidr_blocks = [var.var_saz_ip]
  }

  # Autoriser tout le trafic sortant
  egress {
    # Description de la règle
    description = "Allow all outbound traffic"

    # Tous les ports
    from_port = 0

    # Tous les ports
    to_port = 0

    # -1 = Tous les protocoles
    protocol = "-1"

    # Autoriser vers toutes les IP
    cidr_blocks = ["0.0.0.0/0"]
  }
}
#