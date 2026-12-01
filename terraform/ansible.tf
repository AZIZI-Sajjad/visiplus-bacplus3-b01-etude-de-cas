# Génère automatiquement l'inventaire Ansible à partir du modèle inventory.tftpl,
# pour qu'Ansible sache sur quel serveur se connecter après chaque apply.
resource "local_file" "ansible_inventory" {
  content = templatefile("${path.module}/templates/inventory.tftpl", {
    # Nom de l'EC2 et son IP publique (EIP) : une ligne par serveur dans [webservers].
    servers = { (aws_instance.srv_web_app.tags.Name) = aws_eip.eip_ec2.public_ip }
    # Clé SSH privée qu'Ansible utilisera pour se connecter au serveur.
    var_ssh_private_key_path = var.var_ssh_private_key_path
    # Nom du client, transmis à Ansible comme variable de groupe.
    customer_name = local.lcl_customer_name
    # IP d'administration (la même que pour le Security Group), seule autorisée
    # par UFW en SSH et HTTP.
    admin_ip = var.var_saz_ip
  })
  # Le fichier est écrit directement dans le dossier Ansible.
  filename = "${path.module}/../ansible/inventory.ini"
}