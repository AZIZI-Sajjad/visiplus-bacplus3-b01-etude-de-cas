# Création de l'instance EC2
resource "aws_instance" "srv_web_app" {
  # ID de l'AMI Ubuntu récupérée plus haut
  ami = data.aws_ami.ubuntu.id

  # Type d'instance EC2
  instance_type = "t3.micro"

  # Chiffrer le disque root (`root_block_device`)
  root_block_device {
    encrypted  = true
    kms_key_id = aws_kms_key.aws_kms_key_ent.arn
  }
  # Nom de la clé SSH AWS à utiliser
  key_name = var.var_key_name

  subnet_id = aws_subnet.public.id

  vpc_security_group_ids = [aws_security_group.sg_ec2_web_ssh.id]

  availability_zone = var.var_availability_zone

  # Associe l'IP publique dynamique (Coût = 0$ quand destroy)
  associate_public_ip_address = true
  # Format Cloud-Init ultra-simplifié pour le hostname
  user_data = <<-EOT
#cloud-config
hostname: ${local.lcl_ec2_hostname}
EOT

  # Tags de l'instance
  tags = {
    # Nom affiché dans AWS pour l'instance
    Name = local.lcl_ec2_hostname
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

# Chiffrer le disque root (`root_block_device`)
resource "aws_ebs_volume" "aws_ebs_volume_ent" {
  availability_zone = aws_instance.srv_web_app.availability_zone
  size              = 20
  type              = "gp2"
  encrypted         = true
  kms_key_id        = aws_kms_key.aws_kms_key_ent.arn
  tags = {
    Name = "extra-volume-${local.lcl_ec2_name}"
  }
}

resource "aws_ebs_volume" "sdb" {
  availability_zone = var.var_availability_zone
  # size = aws_instance.srv_web_app.arn
  size       = 2
  encrypted  = true
  kms_key_id = aws_kms_key.aws_kms_key_ent.arn

}

resource "aws_volume_attachment" "ebs_att_sdf" {
  device_name = "/dev/sdf"

  volume_id   = aws_ebs_volume.aws_ebs_volume_ent.id
  instance_id = aws_instance.srv_web_app.id
}


resource "aws_volume_attachment" "ebs_att_sdh" {
  device_name = "/dev/sdh"
  volume_id   = aws_ebs_volume.sdb.id
  instance_id = aws_instance.srv_web_app.id
}

