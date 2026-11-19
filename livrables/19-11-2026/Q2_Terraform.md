# Question 2 – Provisionnement de l'infrastructure avec Terraform

Le code se trouve dans le dossier `terraform/` du dépôt. Il utilise le provider AWS en version `~> 6.0` et déploie tout dans la région de Paris (`eu-west-3`). Chaque ressource est précédée d'un commentaire qui explique à quoi elle sert.

## 1. Architecture déployée

```
                         HTTPS (redirection HTTP -> HTTPS)
Visiteur ───────────────────────────────────────► CloudFront (*.cloudfront.net)
                                                      │  OAC (requêtes signées SigV4)
                                                      ▼
                                              Bucket S3 privé s3-meditrack-<ID compte>
                                              SSE-KMS · versioning · accès public bloqué

Admin (IP /32) ── SSH 22 / HTTP 80 ──► Elastic IP ──► EC2 t3.micro Ubuntu 24.04 (Apache)
                                                      Subnet public 10.0.0.0/24 · eu-west-3a
                                                      VPC 10.0.0.0/16 · Internet Gateway
                                                      EBS chiffrés KMS (racine + 20 Go + 2 Go)
```

Les visiteurs passent par CloudFront, qui lit le site dans le bucket S3. L'EC2 héberge une seconde copie du même site sous Apache ; c'est Ansible qui la configure.

## 2. Organisation des fichiers

J'ai mis chaque type de ressource dans son propre fichier pour que le code reste lisible :

```
terraform/
├── providers.tf          provider AWS et région
├── variables.tf          variables (région, plages réseau, IP d'admin, noms)
├── locals.tf             noms des ressources, types MIME du site
├── aws.tfvars.example    modèle du fichier de variables personnelles
├── data.tf               dernière AMI Ubuntu 24.04 de Canonical
├── vpc.tf, subnets.tf, gateways.tf, routes.tf   réseau
├── security.tf           Security Group de l'EC2
├── kms.tf                clé KMS
├── ec2.tf                instance, Elastic IP, volumes EBS
├── s3.tf                 bucket et fichiers du site
├── cdn.tf                distribution CloudFront
├── ansible.tf            génération de l'inventaire Ansible
├── templates/inventory.tftpl
└── outputs.tf            URL CloudFront, IP de l'EC2, nom du bucket
```

Les noms des ressources sont construits à partir du nom du client (`MediTrack`) : on les retrouve facilement dans la console.

## 3. Le réseau

Le VPC utilise la plage `10.0.0.0/16`, avec le DNS activé. J'y ai créé un seul subnet public, `10.0.0.0/24`, dans la zone `eu-west-3a` ; les instances qui y démarrent reçoivent une IP publique. Une Internet Gateway est attachée au VPC, et la table de routage principale envoie tout le trafic sortant (`0.0.0.0/0`) vers elle.

Le Security Group de l'EC2 n'ouvre que deux ports, SSH (22) et HTTP (80), et seulement pour mon IP d'administration en `/32`. Le trafic sortant reste libre pour les mises à jour.

## 4. Le bucket S3

Un nom de bucket doit être unique dans le monde entier. J'ai donc ajouté l'ID du compte AWS à la fin : `s3-meditrack-<ID du compte>`.

Le bucket est entièrement privé : les quatre options du blocage d'accès public sont activées. Les fichiers sont chiffrés par défaut avec la clé KMS du projet (SSE-KMS), et le versioning permet de récupérer un fichier écrasé ou supprimé par erreur.

Terraform envoie lui-même le contenu de `files/site/` dans le bucket, en donnant à chaque fichier le bon type MIME pour que le navigateur l'affiche au lieu de le télécharger. Un `depends_on` garantit que le chiffrement est actif avant l'envoi.

La bucket policy n'autorise qu'un seul lecteur : le service CloudFront, et uniquement pour cette distribution (condition `AWS:SourceArn`).

## 5. La distribution CloudFront

CloudFront accède au bucket par un Origin Access Control : il signe ses requêtes en SigV4, ce qui évite de rendre le bucket public. La page d'accueil par défaut est `index.html`.

Le paramètre `viewer_protocol_policy = "redirect-to-https"` redirige vers HTTPS toute requête faite en HTTP. La connexion est protégée par le certificat par défaut de CloudFront (`*.cloudfront.net`), puisque le projet n'utilise pas de nom de domaine personnalisé. La distribution n'accepte que la lecture (`GET`, `HEAD`, `OPTIONS`) et utilise la politique de cache *CachingOptimized* gérée par AWS.

Comme les fichiers du bucket sont chiffrés, la politique de la clé KMS autorise CloudFront à s'en servir, là encore uniquement pour cette distribution.

## 6. L'instance EC2

C'est une t3.micro sous Ubuntu 24.04, placée dans le subnet public avec le Security Group et la paire de clés SSH `aws-ci-cd-deploy`. Son nom d'hôte est défini dès le premier démarrage par cloud-init.

Ses trois disques sont chiffrés avec la clé KMS : le volume système, un volume de 20 Go (`/dev/sdf`) et un volume de 2 Go (`/dev/sdh`). Une Elastic IP lui donne une adresse fixe, qui sert pour SSH, pour Ansible et pour les tests.

## 7. La clé KMS

C'est une clé symétrique, avec une rotation automatique chaque année. Après une demande de suppression, elle reste récupérable pendant 20 jours. Elle chiffre à la fois le bucket et les volumes EBS.

## 8. Le lien avec Ansible

À chaque `apply`, Terraform génère `ansible/inventory.ini` à partir du modèle `inventory.tftpl`. Ce fichier contient le nom et l'Elastic IP de l'EC2, l'utilisateur `ubuntu`, le chemin de la clé SSH et le nom du client. Je n'ai donc aucune adresse à recopier à la main entre les deux outils.

```ini
[webservers]
ec2-MediTrack ansible_host=<Elastic IP>

[webservers:vars]
customer_name=meditrack
ansible_user=ubuntu

[all:vars]
ansible_ssh_private_key_file=~/.ssh/aws-ci-cd-deploy
ansible_ssh_common_args='-o StrictHostKeyChecking=no'
```

## 9. Les sorties

En fin de déploiement, Terraform affiche trois valeurs : l'adresse CloudFront du site (`output_cloudfront_url`), l'IP fixe de l'EC2 (`output_ec2_eip`) et le nom du bucket (`output_bucket_name`).

## 10. Les secrets

Le fichier `aws.tfvars`, qui contient les clés d'accès, n'est jamais versionné. Il en va de même pour le state Terraform, le plan `tfplan` et les clés SSH privées : tous sont exclus par le `.gitignore`. Le dépôt ne contient que le modèle `aws.tfvars.example`.
