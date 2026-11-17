# Récupère la dernière image officielle Ubuntu 24.04 (Noble) publiée par Canonical,
# pour que l'EC2 démarre toujours sur une version à jour.
data "aws_ami" "ubuntu" {
  most_recent = true

  # Nom des images Ubuntu 24.04 serveur, architecture amd64, disque gp3.
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  # Compte AWS officiel de Canonical : évite de prendre une image non officielle.
  owners = ["099720109477"]
}

# Récupère la liste des plages d'IP utilisées par CloudFront pour joindre les origines,
# gérée et mise à jour par AWS, utilisée dans le Security Group.
data "aws_ec2_managed_prefix_list" "cloudfront" {
  name = "com.amazonaws.global.cloudfront.origin-facing"
}