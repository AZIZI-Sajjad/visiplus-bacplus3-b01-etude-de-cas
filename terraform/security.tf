# # Création du security group du serveur applicatif
# resource "aws_security_group" "sg_ec2_web_ssh" {
#   # Nom du security group
#   name = var.ec2_hostname

#   # Description du security group
#   description = "allow inbound traffic on port SSH & https and allow all outbound"

#   # Association au VPC par défaut
#   # vpc_id = data.aws_vpc.default.id
#   # vpc_id = data.aws_vpc.main.id
#   vpc_id = aws_vpc.main.id

#   # Autoriser SSH depuis n'importe quelle IP
#   ingress {
#     # Description de la règle
#     description = "Allow ssh (port 22) from all ip adress"

#     # Port source
#     from_port = 22

#     # Port destination
#     to_port = 22

#     # Protocole utilisé
#     protocol = "tcp"

#     # Autoriser uniquement depuis mon IP Publique
#     cidr_blocks = [var.saz_ip]
#   }

#   # Autoriser port https (port TCP ${var.https_port}) depuis n'importe quelle IP
#   ingress {
#     # Description de la règle
#     description = "Allow https (port TCP ${var.https_port}) from any ip adress"

#     # Port source
#     from_port = var.https_port

#     # Port destination
#     to_port = var.https_port

#     # Protocole utilisé
#     protocol = "tcp"

#     # Autoriser depuis aws_ec2_managed_prefix_list de cloudfront
#     prefix_list_ids = [data.aws_ec2_managed_prefix_list.cloudfront.id]
#   }

#   # Autoriser tout le trafic sortant
#   egress {
#     # Description de la règle
#     description = "Allow all outbound traffic"

#     # Tous les ports
#     from_port = 0

#     # Tous les ports
#     to_port = 0

#     # -1 = Tous les protocoles
#     protocol = "-1"

#     # Autoriser vers toutes les IP
#     cidr_blocks = ["0.0.0.0/0"]
#   }

# }

# # 