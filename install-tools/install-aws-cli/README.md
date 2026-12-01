# Référence : 
```bash
https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html
```

## Commandes : 
```bash
mkdir -p .scripts/install-aws-cli

cd .scripts/install-aws-cli

nano -c gpg-public-key-file-name.txt

gpg --import gpg-public-key-file-name.txt

curl -fsSL https://awscli.amazonaws.com/v2/install.sh -o install.sh

curl -fsSL https://awscli.amazonaws.com/v2/install.sh.sig -o install.sh.sig

gpg --verify install.sh.sig install.sh

bash install.sh

/home/sda/.local/bin/aws --version

export PATH=$PATH:/home/sda/.local/bin
```