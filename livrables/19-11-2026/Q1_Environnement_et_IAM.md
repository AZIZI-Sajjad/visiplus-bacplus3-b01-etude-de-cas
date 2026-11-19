# Question 1 – Préparation de l'environnement et gestion des identités

Tout le déploiement se fait depuis un poste Debian 13 (`deb13-64-192`), avec l'utilisateur `sda`.

## 1. Installation de Terraform

Je commence par mettre à jour les dépôts et installer les prérequis.

```bash
sudo apt-get update && sudo apt-get install -y gnupg software-properties-common
```

![](images/q1-01-apt-prerequis.png)

J'ajoute ensuite la clé GPG et le dépôt officiel de HashiCorp, en vérifiant l'empreinte de la clé au passage.

```bash
wget -O- https://apt.releases.hashicorp.com/gpg | gpg --dearmor | sudo tee /usr/share/keyrings/hashicorp-archive-keyring.gpg > /dev/null
gpg --no-default-keyring --keyring /usr/share/keyrings/hashicorp-archive-keyring.gpg --fingerprint
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(grep -oP '(?<=UBUNTU_CODENAME=).*' /etc/os-release || lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
```

![](images/q1-02-depot-hashicorp.png)

Il ne reste plus qu'à installer Terraform. La version installée est la v1.17.2.

```bash
sudo apt update
sudo apt-get install terraform
terraform -version
```

![](images/q1-03-terraform-version.png)

## 2. Installation de l'AWS CLI

Avant d'exécuter l'installeur, je vérifie sa signature GPG. Il me faut donc `gnupg` :

```bash
sudo apt-get install -y gnupg
```

![](images/q1-04-gnupg.png)

J'importe la clé publique de l'équipe AWS CLI :

```bash
mkdir -p .scripts/install-aws-cli
cd .scripts/install-aws-cli
nano -c gpg-public-key-file-name.txt
gpg --import gpg-public-key-file-name.txt
```

![](images/q1-05-gpg-import-aws.png)

Puis je télécharge l'installeur et sa signature, et je vérifie que l'un correspond bien à l'autre :

```bash
curl -fsSL https://awscli.amazonaws.com/v2/install.sh -o install.sh
curl -fsSL https://awscli.amazonaws.com/v2/install.sh.sig -o install.sh.sig
gpg --verify install.sh.sig install.sh
```

![](images/q1-06-gpg-verify-aws.png)

La signature est valide : j'installe l'AWS CLI (version 2.40.4) et j'ajoute son dossier au `PATH`.

```bash
bash install.sh
/home/sda/.local/bin/aws --version
export PATH=$PATH:/home/sda/.local/bin
```

![](images/q1-07-aws-cli-version.png)

## 3. Installation d'Ansible

J'ai repris la procédure de la documentation officielle d'Ansible pour Debian dans un petit script : il ajoute la clé GPG et le dépôt Ansible, installe le paquet puis affiche la version.

![](images/q1-08-script-install-ansible.png)

```bash
mkdir ~/.scripts/install-ansible
cd ~/.scripts/install-ansible
nano -c install-ansible.sh
chmod a+x install-ansible.sh
sudo ./install-ansible.sh
```

![](images/q1-09-lancement-install-ansible.png)

## 4. Utilisateur IAM au moindre privilège

Je ne déploie pas avec le compte root. J'ai créé une politique avec les droits strictement nécessaires (`saz-politique-1`), je l'ai attachée à un groupe (`saz-groupe-1`), puis j'ai mis l'utilisateur `saz-technicien` dans ce groupe. C'est cet utilisateur qu'utilisent l'AWS CLI et Terraform.

### 4.1 La politique `saz-politique-1`

La politique ne couvre que les quatre services créés par Terraform : EC2 (VPC compris), S3, CloudFront et KMS. Les actions sont listées une par une ; seules quelques lectures utilisent un joker (`ec2:Describe*`, `s3:Get*`, `s3:List*`). Pour S3, les droits ne portent que sur les buckets dont le nom commence par `s3-meditrack-`. Pour EC2 et KMS, une condition `aws:RequestedRegion` les limite à la région de Paris (`eu-west-3`). Enfin, la politique ne donne aucun droit IAM : l'utilisateur ne peut ni créer de comptes ni élargir ses propres droits.

Voici la politique complète, aussi présente dans le dépôt (`files/aws/iam_policy/iam_policy.json`) :

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ListingGlobal",
      "Effect": "Allow",
      "Action": [
        "s3:ListAllMyBuckets",
        "cloudfront:ListDistributions",
        "cloudfront:ListOriginAccessControls",
        "kms:ListKeys",
        "kms:ListAliases"
      ],
      "Resource": "*"
    },
    {
      "Sid": "EC2Lecture",
      "Effect": "Allow",
      "Action": ["ec2:Describe*", "ec2:GetManagedPrefixListEntries"],
      "Resource": "*"
    },
    {
      "Sid": "EC2ReseauInstance",
      "Effect": "Allow",
      "Action": [
        "ec2:CreateVpc", "ec2:DeleteVpc", "ec2:ModifyVpcAttribute",
        "ec2:CreateSubnet", "ec2:DeleteSubnet", "ec2:ModifySubnetAttribute",
        "ec2:CreateInternetGateway", "ec2:DeleteInternetGateway",
        "ec2:AttachInternetGateway", "ec2:DetachInternetGateway",
        "ec2:CreateRouteTable", "ec2:DeleteRouteTable", "ec2:CreateRoute",
        "ec2:AssociateRouteTable", "ec2:DisassociateRouteTable",
        "ec2:CreateSecurityGroup", "ec2:DeleteSecurityGroup",
        "ec2:AuthorizeSecurityGroupIngress", "ec2:AuthorizeSecurityGroupEgress",
        "ec2:RevokeSecurityGroupEgress",
        "ec2:RunInstances", "ec2:TerminateInstances", "ec2:CreateTags",
        "ec2:CreateVolume", "ec2:DeleteVolume",
        "ec2:AttachVolume", "ec2:DetachVolume",
        "ec2:AllocateAddress", "ec2:ReleaseAddress",
        "ec2:AssociateAddress", "ec2:DisassociateAddress"
      ],
      "Resource": "*",
      "Condition": { "StringEquals": { "aws:RequestedRegion": "eu-west-3" } }
    },
    {
      "Sid": "S3",
      "Effect": "Allow",
      "Action": [
        "s3:CreateBucket", "s3:DeleteBucket",
        "s3:Get*", "s3:List*",
        "s3:PutBucketTagging",
        "s3:PutBucketPublicAccessBlock",
        "s3:PutEncryptionConfiguration",
        "s3:PutBucketVersioning",
        "s3:PutBucketPolicy", "s3:DeleteBucketPolicy",
        "s3:PutObject", "s3:DeleteObject", "s3:DeleteObjectVersion"
      ],
      "Resource": ["arn:aws:s3:::s3-meditrack-*", "arn:aws:s3:::s3-meditrack-*/*"]
    },
    {
      "Sid": "CloudFront",
      "Effect": "Allow",
      "Action": [
        "cloudfront:CreateOriginAccessControl",
        "cloudfront:GetOriginAccessControl",
        "cloudfront:DeleteOriginAccessControl",
        "cloudfront:CreateDistribution",
        "cloudfront:GetDistribution",
        "cloudfront:GetDistributionConfig",
        "cloudfront:UpdateDistribution",
        "cloudfront:DeleteDistribution",
        "cloudfront:TagResource",
        "cloudfront:ListTagsForResource"
      ],
      "Resource": "*"
    },
    {
      "Sid": "KMS",
      "Effect": "Allow",
      "Action": [
        "kms:CreateKey", "kms:DescribeKey",
        "kms:GetKeyPolicy", "kms:PutKeyPolicy",
        "kms:EnableKeyRotation", "kms:GetKeyRotationStatus",
        "kms:ListResourceTags", "kms:ScheduleKeyDeletion",
        "kms:GenerateDataKey*", "kms:Decrypt", "kms:CreateGrant"
      ],
      "Resource": "*",
      "Condition": { "StringEquals": { "aws:RequestedRegion": "eu-west-3" } }
    }
  ]
}
```

### 4.2 Création dans la console AWS

Dans la console, j'ouvre le service IAM.

![](images/q1-10-console-iam.png)

La liste des politiques, avant la création :

![](images/q1-11-liste-politiques.png)

Je colle la politique dans l'éditeur JSON.

![](images/q1-12-politique-json.png)

Je la nomme `saz-politique-1`.

![](images/q1-13-nom-politique.png)

Le récapitulatif confirme les quatre services autorisés, avec EC2 et KMS limités à `eu-west-3`.

![](images/q1-14-recap-politique.png)

La politique est créée :

![](images/q1-15-politique-creee.png)

Je crée ensuite le groupe `saz-groupe-1` et je lui attache la politique.

![](images/q1-16-creation-groupe.png)

![](images/q1-17-groupe-cree.png)

Puis je crée l'utilisateur `saz-technicien` :

![](images/q1-18-liste-utilisateurs.png)

![](images/q1-19-creation-utilisateur.png)

Je l'ajoute au groupe `saz-groupe-1`, dont il récupère les droits.

![](images/q1-20-ajout-groupe.png)

![](images/q1-21-verification.png)

![](images/q1-22-utilisateur-cree.png)

![](images/q1-23-utilisateur-liste.png)

### 4.3 Clé d'accès pour l'AWS CLI

Depuis la fiche de `saz-technicien`, je crée une clé d'accès pour l'usage « Interface de ligne de commande (CLI) », avec la description `aws-cli-access-key`. AWS n'affiche la clé secrète qu'une seule fois. Je ne l'enregistre jamais dans le dépôt.

![](images/q1-24-creer-cle.png)

![](images/q1-25-cle-cli.png)

![](images/q1-26-description-cle.png)

![](images/q1-27-cle-generee.png)

## 5. Configuration et test de l'accès

Je configure l'AWS CLI avec les clés de `saz-technicien` et la région `eu-west-3`.

```bash
aws configure
```

![](images/q1-28-aws-configure.png)

`aws sts get-caller-identity` confirme que mes commandes passent bien par `saz-technicien` :

```bash
aws sts get-caller-identity
```

![](images/q1-29-sts-get-caller-identity.png)

Et `aws s3 ls` répond : les droits fonctionnent.

```bash
aws s3 ls
```

![](images/q1-30-aws-s3-ls.png)

## 6. Récupération du projet

Je clone le dépôt sur le poste de déploiement :

```bash
git clone git@github.com:AZIZI-Sajjad/visiplus-bacplus3-b01-etude-de-cas.git
cd visiplus-bacplus3-b01-etude-de-cas
ls -al
```

![](images/q1-31-git-clone.png)
