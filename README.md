# MediTrack Cloud Deployment

Étude de cas du Bachelor Administrateur système DevOps (Bloc 1) : automatiser le déploiement d'une infrastructure dans le cloud AWS avec Terraform et Ansible.

## Contexte

GreenOps Solutions est une ESN spécialisée dans l'automatisation d'infrastructures sur AWS. Elle accompagne MediTrack, une PME du secteur médical dont le site, MediTrack Online, sert au suivi et à la maintenance du matériel médical des hôpitaux et cliniques en Europe.

Jusqu'ici, MediTrack déployait à la main, avec des retards, des erreurs et une maintenance lourde. Le projet automatise toute la chaîne : Terraform crée l'infrastructure, Ansible configure le serveur web. Les données étant soumises au RGPD et à l'HDS, la sécurité est intégrée dès le code : moindre privilège IAM, chiffrement KMS et HTTPS.

Site en ligne : <https://dpbbw0wk0m5n4.cloudfront.net>

## Schéma technique

```mermaid
flowchart LR
    USER["Visiteur"]
    ADMIN["Administrateur<br/>Terraform + Ansible"]

    subgraph AWS ["Compte AWS · région eu-west-3 (Paris)"]
        CF["CloudFront<br/>HTTPS, HTTP redirigé<br/>certificat *.cloudfront.net"]
        S3["Bucket S3 privé<br/>s3-meditrack-ID<br/>SSE-KMS · versioning"]
        KMS["Clé KMS<br/>rotation automatique"]

        subgraph VPC ["VPC 10.0.0.0/16"]
            IGW["Internet Gateway"]
            subgraph SUBNET ["Subnet public 10.0.0.0/24 · eu-west-3a"]
                subgraph SG ["Security Group : 22 et 80 depuis l'IP admin uniquement"]
                    EC2["EC2 t3.micro Ubuntu 24.04<br/>Apache + UFW<br/>EBS chiffrés"]
                end
            end
        end
        EIP["Elastic IP"]
    end

    USER -->|HTTPS| CF
    CF -->|OAC, requêtes signées| S3
    S3 -.->|chiffrement| KMS
    EC2 -.->|chiffrement des disques| KMS
    ADMIN -->|terraform apply| AWS
    ADMIN -->|SSH / Ansible| EIP
    EIP --- EC2
    IGW --- SUBNET
```

Le site est publié par CloudFront, qui lit les fichiers dans un bucket S3 privé : seul CloudFront y a accès. L'instance EC2 héberge une seconde copie du même site sous Apache ; elle n'est joignable que depuis l'IP d'administration.

## Déploiement

```mermaid
flowchart LR
    T["Terraform<br/>init · plan · apply"] --> I["Infrastructure AWS<br/>+ inventaire Ansible généré"]
    I --> A["Ansible<br/>ansible-playbook"] --> W["Serveur web configuré<br/>site en ligne"]
```

```bash
terraform -chdir=terraform init
cp terraform/aws.tfvars.example terraform/aws.tfvars    # puis remplir les valeurs
terraform -chdir=terraform plan -var-file=aws.tfvars -out=tfplan
terraform -chdir=terraform apply tfplan

ansible-playbook -i ansible/inventory.ini ansible/web_serveur.yml

# quand l'environnement ne sert plus
terraform -chdir=terraform destroy -var-file=aws.tfvars -auto-approve
```

## Organisation du dépôt

```
.
├── terraform/        infrastructure AWS (VPC, S3, CloudFront, EC2, KMS)
├── ansible/          configuration du serveur (Apache, site, UFW, SSH)
├── files/site/       site statique MediTrack Online
├── files/aws/        politique IAM de l'utilisateur de déploiement
├── images/           captures des tests
└── livrables/        documents de l'étude de cas
```

## Livrables

Les documents finaux se trouvent à la racine de [`livrables/`](livrables/).

| Document | Contenu |
|---|---|
| [Feuille de travail (PDF)](<livrables/FT_Etude de cas GreenOps Solutions - AZIZI Sajjad.pdf>) | Copie rendue à l'école : réponses aux 5 questions avec les captures |
| [Feuille de travail (Word)](<livrables/FT_Etude de cas GreenOps Solutions - AZIZI Sajjad.docx>) | Version modifiable de la copie |
| [00_Synthese.md](livrables/00_Synthese.md) | Contexte, démarche, résultats et architecture |
| [Q1_Environnement_et_IAM.md](livrables/Q1_Environnement_et_IAM.md) | Installation de Terraform, AWS CLI et Ansible, utilisateur IAM au moindre privilège |
| [Q2_Terraform.md](livrables/Q2_Terraform.md) | Explication du code Terraform |
| [Q3_Ansible.md](livrables/Q3_Ansible.md) | Explication du playbook et des rôles Ansible |
| [Q4_Deploiement_et_tests.md](livrables/Q4_Deploiement_et_tests.md) | Déploiement complet, sorties et tests d'accès |
| [Q5_Securite_et_conformite.md](livrables/Q5_Securite_et_conformite.md) | IAM, chiffrement, TLS, RGPD et HDS |
| [Rapport_MediTrack_GreenOps.pdf](livrables/Rapport_MediTrack_GreenOps.pdf) | Les documents Markdown réunis en un PDF |

Les autres dossiers de `livrables/` :

- [`livrables/docs/`](livrables/docs/) : l'énoncé de l'étude de cas ;
- [`livrables/images/`](livrables/images/) : les captures utilisées dans les documents ;
- [`livrables/brouillons/`](livrables/brouillons/) : notes de travail, checklist, TODO, ancien README et modèle de la feuille de travail.
