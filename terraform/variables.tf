############## Variables utilisées directement

# Valeur du tag ManagedBy, pour savoir qui gère les ressources.
variable "var_manage_by" {
  type        = string
  description = "Gestionnaire des ressources (tag ManagedBy) - Utilisée dans cdn.tf"
  default     = "saz-terraform"
}

# Dossier local qui contient les fichiers du site à envoyer dans S3.
variable "var_file_index_html" {
  type        = string
  description = "Dossier local des fichiers du site - Utilisée dans s3.tf"
  default     = "../files/site"
}

# Environnement de déploiement, repris dans les tags.
variable "var_environment" {
  type        = string
  description = "Environnement (tag Environment) - Utilisée dans cdn.tf et s3.tf"
  default     = "prod "
}

# Identifiants de l'utilisateur IAM pour se connecter à AWS.
variable "var_access_key" {
  type        = string
  description = "Access Key - Non utilisée (connexion via le profil AWS CLI)"
}

variable "var_secret_key" {
  type        = string
  description = "Secret Key - Non utilisée (connexion via le profil AWS CLI)"
}

# Région AWS où l'infrastructure est déployée (Paris par défaut).
variable "var_aws_region" {
  type        = string
  description = "Région AWS - Utilisée dans providers.tf"
  default     = "eu-west-3"
}

# Ton IP publique en /32 : seule autorisée en SSH et HTTP sur l'EC2.
variable "var_saz_ip" {
  type        = string
  description = "IP publique d'administration en /32 - Utilisée dans security.tf"
  default     = ""
}

# Port HTTPS du serveur web.
variable "var_https_port" {
  type        = string
  description = "Port HTTPS 443 - Non utilisée"
  default     = "443"
}

# Port HTTP du serveur web, ouvert à ton IP dans le Security Group.
variable "var_http_port" {
  type        = string
  description = "Port HTTP 80 - Utilisée dans security.tf"
  default     = "80"
}

# Plage d'adresses privées de tout le VPC.
variable "var_cidr_block" {
  type        = string
  description = "Plage d'adresses du VPC - Utilisée dans vpc.tf"
  default     = "10.0.0.0/16"
}

# Plage d'adresses du subnet public, incluse dans celle du VPC.
variable "var_subnet_cidr_block" {
  type        = string
  description = "Plage d'adresses du subnet public - Utilisée dans subnets.tf"
  default     = "10.0.0.0/24"
}

# Zone de disponibilité commune au subnet, à l'EC2 et aux volumes EBS.
variable "var_availability_zone" {
  type        = string
  description = "Zone de disponibilité - Utilisée dans subnets.tf et ec2.tf"
  default     = "eu-west-3a"
}

############## Variables complétées par les locals (nom de base + nom du client)

# Nom de base de l'Origin Access Control CloudFront.
variable "var_cloudfront_oac_name" {
  type        = string
  description = "Nom de base de l'OAC CloudFront - Utilisée dans locals.tf et cdn.tf"
  default     = "cloudfront-oac"
}

# Préfixe du nom du bucket S3.
variable "var_s3_bucket_name" {
  type        = string
  description = "Préfixe du nom du bucket S3 - Utilisée dans locals.tf"
  default     = "s3"
}

# Nom du client, ajouté à la fin du nom de toutes les ressources.
variable "var_customer_name" {
  type        = string
  description = "Nom du client - Utilisée dans locals.tf"
  default     = "MediTrack"
}

# Nom de base du VPC.
variable "var_vpc_name" {
  type        = string
  description = "Nom de base du VPC - Utilisée dans locals.tf"
  default     = "VPC"
}

# Nom de base de l'EC2.
variable "var_ec2_name" {
  type        = string
  description = "Nom de base de l'EC2 - Utilisée dans locals.tf"
  default     = "EC2"
}

# Nom de la paire de clés SSH enregistrée dans AWS.
variable "var_key_name" {
  type        = string
  description = "Nom de la paire de clés SSH dans AWS - Utilisée dans ec2.tf"
  default     = "aws-ci-cd-deploy"
}

# Chemin de la clé privée SSH sur ton PC, écrit dans l'inventaire Ansible.
variable "var_ssh_private_key_path" {
  type        = string
  description = "Chemin local de la clé privée SSH - Utilisée dans ansible.tf"
  default     = "~/.ssh/aws-ci-cd-deploy"
}

# Nom d'hôte de base de l'EC2, aussi utilisé comme nom du Security Group.
variable "var_ec2_hostname" {
  type        = string
  description = "Nom d'hôte de base de l'EC2 - Utilisée dans locals.tf et security.tf"
  default     = "ec2"
}

# Nom de base de la passerelle Internet.
variable "var_internetGateway_name" {
  type        = string
  description = "Nom de base de la passerelle Internet - Utilisée dans locals.tf"
  default     = "internetGateway"
}

# Nom de base de la table de routage.
variable "var_routing_table_name" {
  type        = string
  description = "Nom de base de la table de routage - Utilisée dans locals.tf"
  default     = "default-route-table"
}