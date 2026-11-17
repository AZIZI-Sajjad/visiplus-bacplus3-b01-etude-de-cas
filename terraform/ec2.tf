# Serveur web du projet : Ubuntu 24.04 en t3.micro, dans le subnet public,
# protégé par le Security Group et configuré ensuite par Ansible.
resource "aws_instance" "srv_web_app" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t3.micro"

  # Disque système chiffré avec la clé KMS du projet.
  root_block_device {
    encrypted  = true
    kms_key_id = aws_kms_key.aws_kms_key_ent.arn
  }

  # Clé SSH enregistrée dans AWS, utilisée par Ansible pour se connecter.
  key_name = var.var_key_name

  # Placement réseau : subnet public, Security Group et zone de disponibilité.
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.sg_ec2_web_ssh.id]
  availability_zone      = var.var_availability_zone

  # IP publique temporaire au démarrage, remplacée ensuite par l'Elastic IP.
  associate_public_ip_address = true

  # Cloud-init : définit le nom d'hôte du serveur dès le premier démarrage.
  user_data = <<-EOT
#cloud-config
hostname: ${local.lcl_ec2_hostname}
EOT

  tags = {
    Name = local.lcl_ec2_hostname
  }
}

# Adresse IP publique fixe donnée à l'EC2 : elle ne change pas si le serveur redémarre.
# Ansible s'en sert pour se connecter au serveur.
#
# Une fois créée, AWS donne :
#   public_ip  : l'adresse IP (ex : 52.47.10.25)
#   public_dns : son nom DNS (ex : ec2-52-47-10-25.eu-west-3.compute.amazonaws.com)
resource "aws_eip" "eip_ec2" {
  instance = aws_instance.srv_web_app.id
  domain   = "vpc"
}

# Volume de données de 20 Go, chiffré avec la clé KMS,
# créé dans la même zone que l'instance pour pouvoir y être attaché.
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

# Second volume de données de 2 Go, lui aussi chiffré avec la clé KMS.
resource "aws_ebs_volume" "sdb" {
  availability_zone = var.var_availability_zone
  size              = 2
  encrypted         = true
  kms_key_id        = aws_kms_key.aws_kms_key_ent.arn
}

# Attache le volume de 20 Go à l'EC2, visible sous /dev/sdf.
resource "aws_volume_attachment" "ebs_att_sdf" {
  device_name = "/dev/sdf"
  volume_id   = aws_ebs_volume.aws_ebs_volume_ent.id
  instance_id = aws_instance.srv_web_app.id
}

# Attache le volume de 2 Go à l'EC2, visible sous /dev/sdh.
resource "aws_volume_attachment" "ebs_att_sdh" {
  device_name = "/dev/sdh"
  volume_id   = aws_ebs_volume.sdb.id
  instance_id = aws_instance.srv_web_app.id
}