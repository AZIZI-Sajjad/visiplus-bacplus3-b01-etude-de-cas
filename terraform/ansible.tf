resource "local_file" "ansible_inventory" {
  content = templatefile("${path.module}/templates/inventory.tftpl", {
    servers                  = { (aws_instance.srv_web_app.tags.Name) = aws_eip.eip_ec2.public_ip }
    var_ssh_private_key_path = var.var_ssh_private_key_path
  })
  filename = "${path.module}/../ansible/inventory.ini"
}