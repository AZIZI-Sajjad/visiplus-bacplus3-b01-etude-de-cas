# Noms des ressources, construits à partir du nom du client pour les retrouver facilement dans AWS.
locals {
  # Le nom d'un bucket S3 doit être unique dans le monde : c'est pour ça qu'on ajoute
  # l'ID du compte AWS à la fin. Il ne doit pas non plus contenir de majuscules ni de "_".
  # lower   : remplace les majuscules par des minuscules
  # replace : remplace les "_" par des "-"
  lcl_s3_bucket_name = lower(replace("${var.var_s3_bucket_name}-${var.var_customer_name}-${data.aws_caller_identity.aws_caller_identity_ent.id}", "_", "-"))

  # Nom du client en minuscules, transmis à Ansible par l'inventaire.
  lcl_customer_name = lower("${var.var_customer_name}")

  # Noms des autres ressources : nom de base suivi du nom du client.
  lcl_suffix_name          = "${var.var_ec2_name}-${var.var_customer_name}"
  lcl_vpc_name             = "${var.var_vpc_name}-${var.var_customer_name}"
  lcl_ec2_name             = "${var.var_ec2_name}-${var.var_customer_name}"
  lcl_ec2_hostname         = "${var.var_ec2_hostname}-${var.var_customer_name}"
  lcl_internetGateway_name = "${var.var_internetGateway_name}-${var.var_customer_name}"
  lcl_cloudfront_oac_name  = "${var.var_cloudfront_oac_name}-${var.var_customer_name}"
  lcl_routing_table_name   = "${var.var_routing_table_name}-${var.var_customer_name}"
}

# Type MIME de chaque extension, pour que le navigateur affiche les fichiers du site
# au lieu de les télécharger.
locals {
  mime_types = {
    "html" = "text/html"
    "css"  = "text/css"
    "js"   = "application/javascript"
    "json" = "application/json"
    "png"  = "image/png"
    "jpg"  = "image/jpeg"
    "jpeg" = "image/jpeg"
    "gif"  = "image/gif"
    "svg"  = "image/svg+xml"
    "ico"  = "image/x-icon"
  }
}