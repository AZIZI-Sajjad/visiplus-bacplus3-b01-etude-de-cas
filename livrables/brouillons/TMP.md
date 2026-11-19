```bash
# Prérequis
sudo apt-get update && sudo apt-get install -y gnupg software-properties-common

# Dépôt HashiCorp
wget -O- https://apt.releases.hashicorp.com/gpg | gpg --dearmor | sudo tee /usr/share/keyrings/hashicorp-archive-keyring.gpg > /dev/null
gpg --no-default-keyring --keyring /usr/share/keyrings/hashicorp-archive-keyring.gpg --fingerprint
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(grep -oP '(?<=UBUNTU_CODENAME=).*' /etc/os-release || lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list

# Installation de Terraform
sudo apt update
sudo apt-get install terraform
terraform -version

# Prérequis AWS CLI
sudo apt-get install -y gnupg
mkdir -p .scripts/install-aws-cli
cd .scripts/install-aws-cli
nano -c gpg-public-key-file-name.txt
gpg --import gpg-public-key-file-name.txt

# Téléchargement et vérification de l'installeur AWS CLI
curl -fsSL https://awscli.amazonaws.com/v2/install.sh -o install.sh
curl -fsSL https://awscli.amazonaws.com/v2/install.sh.sig -o install.sh.sig
ll
gpg --verify install.sh.sig install.sh

# Installation d'AWS CLI
bash install.sh
/home/sda/.local/bin/aws --version

# Configuration et test de l'accès
aws configure
aws sts get-caller-identity
aws s3 ls


```