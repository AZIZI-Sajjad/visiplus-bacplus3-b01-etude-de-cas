locals {
  # convertir les majuscules en minuscule et , "_" en "-" si besoin, car le nom de bucket S3 ne peut pas contenir les majuscules nin , "_" et "-"
  # lower : pour rempalcer les majuscules par minuscule
  # replace : Remplacer les caractères : ICI : "_", "-"
  # Nom du bucket S3 doit être unique dan sle monde 
  lcl_s3_bucket_name       = lower(replace("${var.var_s3_bucket_name}-${var.var_customer_name}-${data.aws_caller_identity.aws_caller_identity_ent.id}", "_", "-"))
  lcl_customer_name       = lower("${var.var_customer_name}")
  lcl_suffix_name          = "${var.var_ec2_name}-${var.var_customer_name}"
  lcl_vpc_name             = "${var.var_vpc_name}-${var.var_customer_name}"
  lcl_ec2_name             = "${var.var_ec2_name}-${var.var_customer_name}"
  lcl_ec2_hostname         = "${var.var_ec2_hostname}-${var.var_customer_name}"
  lcl_internetGateway_name = "${var.var_internetGateway_name}-${var.var_customer_name}"
  lcl_cloudfront_oac_name  = "${var.var_cloudfront_oac_name}-${var.var_customer_name}"
  lcl_routing_table_name   = "${var.var_routing_table_name}-${var.var_customer_name}"
}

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
