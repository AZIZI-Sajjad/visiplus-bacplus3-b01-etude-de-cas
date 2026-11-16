# Génère l'inventaire Ansible depuis templates/inventory.tftpl
resource "local_file" "ansible_inventory" {
  content = templatefile("${path.module}/templates/inventory.tftpl", {
    # Construction de l'inventaire : clé -> ${name}, valeur -> ${ip}
    servers = { (aws_instance.srv_web_app.tags.Name) = aws_eip.eip_ec2.public_ip }
    # Construction de l'inventaire : -> ${var_ssh_private_key_path}
    var_ssh_private_key_path = var.var_ssh_private_key_path
    customer_name = local.lcl_customer_name
  })
  filename = "${path.module}/../ansible/inventory.ini"
}