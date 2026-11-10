# Création de l'instance EC2
resource "aws_instance" "srv_web_app" {
  # ID de l'AMI Ubuntu récupérée plus haut
  ami = data.aws_ami.ubuntu.id

  # Type d'instance EC2
  instance_type = "t3.micro"

  # Nom de la clé SSH AWS à utiliser
  key_name = var.key_name

  subnet_id = aws_subnet.public.id

 # Associe l'IP publique dynamique (Coût = 0$ quand destroy)
 associate_public_ip_address = true
  # Format Cloud-Init ultra-simplifié pour le hostname
  user_data = <<-EOT
#cloud-config
hostname: ${local.ec2_hostname}
EOT

  # Tags de l'instance
  tags = {
    # Nom affiché dans AWS pour l'instance
    Name = local.ec2_hostname
  }
}


# EIP attachée à ec2 (srv_web_app) : IP publique fixe → DNS public stable utilisé comme origine CloudFront
# domain = "vpc" : EIP allouée dans le scope VPC (remplace l'ancien argument vpc = true)
#
# Attributs générés automatiquement par AWS après création (lecture seule) :
# public_ip  : IP publique de l'EIP (ex : 52.47.10.25)
# public_dns : nom DNS de cette IP, forme ec2-x-x-x-x.<region>.compute.amazonaws.com
#              (ex : ec2-52-47-10-25.eu-west-3.compute.amazonaws.com) → origine CloudFront (pas d'IP acceptée)

resource "aws_eip" "eip_ec2" {
  instance = aws_instance.srv_web_app.id
  domain   = "vpc"
}


data "aws_ebs_default_kms_key" "current" {}

resource "aws_ebs_volume" "example" {
  availability_zone = "us-west-2a"

  encrypted  = true
  kms_key_id = data.aws_ebs_default_kms_key.current.key_arn
}
