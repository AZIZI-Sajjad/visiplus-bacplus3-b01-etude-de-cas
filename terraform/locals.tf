locals {
  name_suffix          = "${var.ec2_name}-${var.customer_name}"
  vpc_name             = "${var.vpc_name}-${var.customer_name}"
  ec2_name             = "${var.ec2_name}-${var.customer_name}"
  ec2_hostname         = "${var.ec2_hostname}-${var.customer_name}"
  internetGateway_name = "${var.internetGateway_name}-${var.customer_name}"
}
