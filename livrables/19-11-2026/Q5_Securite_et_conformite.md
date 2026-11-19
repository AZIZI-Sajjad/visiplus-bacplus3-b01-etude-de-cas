# Question 5 – Conformité, sécurité et capitalisation

Les données de MediTrack relèvent du RGPD et de l'HDS. J'ai organisé leur protection autour de trois axes : les identités (IAM), le chiffrement des données stockées et le chiffrement des échanges (TLS). Toutes ces mesures sont écrites dans le code Terraform ou Ansible : elles sont réappliquées à l'identique à chaque déploiement.

## 1. Gestion des identités (IAM)

Le compte root ne sert pas au déploiement. Terraform et l'AWS CLI utilisent un utilisateur dédié, `saz-technicien`. Il reçoit ses droits par le groupe `saz-groupe-1`, qui porte la politique `saz-politique-1`.

Cette politique suit le principe du moindre privilège. Elle couvre seulement les quatre services du projet (EC2, S3, CloudFront et KMS), avec des actions listées une par une et aucun droit IAM. Les droits S3 ne s'appliquent qu'aux buckets `s3-meditrack-*`, et ceux d'EC2 et de KMS qu'à la région de Paris.

Le même principe vaut entre les services : CloudFront peut lire le bucket et utiliser la clé KMS, mais uniquement pour sa propre distribution (condition `AWS:SourceArn`).

![](images/q1-14-recap-politique.png)

![](images/q1-29-sts-get-caller-identity.png)

Enfin, aucun secret n'est versionné. Les clés d'accès (`aws.tfvars`), le state Terraform, le plan `tfplan` et les clés SSH privées sont exclus par le `.gitignore`.

## 2. Chiffrement au repos

Le projet a sa propre clé KMS, dont la rotation est automatique chaque année. Elle chiffre les trois volumes EBS de l'EC2 (le disque système, le volume de 20 Go et celui de 2 Go), ainsi que tous les fichiers du bucket S3 (SSE-KMS). Le versioning du bucket permet de revenir à une version précédente d'un fichier écrasé ou supprimé.

## 3. Chiffrement en transit (TLS)

Les visiteurs se connectent à CloudFront en HTTPS, avec le certificat `*.cloudfront.net`. Toute requête en HTTP est redirigée vers HTTPS.

Entre CloudFront et S3, l'Origin Access Control signe chaque requête en SigV4. S3 refuse tout accès qui ne vient pas de la distribution.

Pour administrer l'EC2, j'utilise SSH avec la clé `aws-ci-cd-deploy`. Ansible désactive la connexion en root et l'authentification par mot de passe.

![](images/q4-11-site-cloudfront-https.png)

## 4. Exposition réseau

Le bucket est entièrement privé : le blocage de l'accès public est activé avec ses quatre options, et un accès direct renvoie une erreur `403`.

Sur l'EC2, deux filtres se complètent. Le Security Group n'accepte SSH et HTTP que depuis mon IP en `/32`. Sur le système, UFW refuse par défaut toute connexion entrante, sauf sur les ports 22 et 80. Le port 443 n'est pas ouvert sur l'EC2 : en HTTPS, le site n'est accessible que par CloudFront.

![](images/q4-13-ec2-https-timeout.png)

Les fichiers du site appartiennent à `root`. Apache, qui tourne sous `www-data`, peut les lire mais pas les modifier. L'EC2 démarre toujours sur la dernière image Ubuntu 24.04 officielle de Canonical, et Ansible met à jour le cache apt à chaque passage.

## 5. Tester avant de déployer

Aucune modification ne part en production sans contrôle. Côté Terraform, je relis le plan enregistré avec `-out=tfplan` avant de l'appliquer. Côté Ansible, je passe d'abord `--syntax-check`, puis `--check`. Après l'exécution, un second passage du playbook doit afficher `changed=0`.

## 6. RGPD et HDS

Toutes les ressources régionales (VPC, EC2, EBS, S3, KMS) sont situées à Paris, dans la région `eu-west-3` : les données restent dans l'Union européenne. AWS est certifié Hébergeur de Données de Santé pour cette région.

Le site MediTrack Online est statique et ne collecte aucune donnée de santé. Si un jour il devait traiter des données de patients, il faudrait en plus signer avec AWS un contrat couvrant le périmètre HDS.

## 7. Vérifications

Pour contrôler les mesures sur une infrastructure déployée, j'utilise ces commandes :

```bash
aws sts get-caller-identity                                   # saz-technicien
curl -IL http://<distribution>                                # 301 puis 200
curl -I https://<bucket>.s3.eu-west-3.amazonaws.com/index.html  # 403
aws ec2 describe-volumes --query 'Volumes[].[VolumeId,Encrypted]' --output table  # True
aws s3api get-bucket-encryption --bucket <bucket>             # aws:kms
aws s3api get-public-access-block --bucket <bucket>           # 4 options à true
aws kms get-key-rotation-status --key-id <id>                 # KeyRotationEnabled: true
sudo ufw status verbose                                       # deny (incoming), 22 et 80 autorisés
```

## 8. Capitalisation

Pour l'équipe GreenOps Solutions, tout est réuni dans le dépôt GitHub <https://github.com/AZIZI-Sajjad/visiplus-bacplus3-b01-etude-de-cas> : le code Terraform et Ansible commenté, le site statique (`files/site/`), le `README.md` avec le schéma et l'ordre de déploiement, le `CHECKLIST.md` avec les commandes de test, et ce dossier de livrables.

Pour redéployer, il suffit de reprendre la Question 4 : `init`, `plan`, `apply`, puis `ansible-playbook`. On lance `destroy` quand l'environnement ne sert plus.
