# MediTrack Cloud Deployment

Étude de cas du Bachelor Administrateur système DevOps (Bloc 1) : automatiser le déploiement d'une infrastructure dans le cloud AWS avec Terraform et Ansible.

## Contexte

GreenOps Solutions est une ESN spécialisée dans l'automatisation d'infrastructures sur AWS. Elle accompagne MediTrack, une PME du secteur médical dont le site, MediTrack Online, sert au suivi et à la maintenance du matériel médical des hôpitaux et cliniques en Europe.

Jusqu'ici, MediTrack déployait à la main, avec des retards, des erreurs et une maintenance lourde. Le projet automatise toute la chaîne : Terraform crée l'infrastructure, Ansible configure le serveur web. Les données étant soumises au RGPD et à l'HDS, la sécurité est intégrée dès le code : moindre privilège IAM, chiffrement KMS et HTTPS.

Site en ligne : <https://d1ncprb7xvy6st.cloudfront.net>

## Schéma technique

```mermaid
---
config:
  theme: dark
  themeVariables:
    fontSize: "18px"
    clusterBkg: "#1e1b4b"
    clusterBorder: "#a5b4fc"
    titleColor: "#f8fafc"
    lineColor: "#cbd5e1"
    edgeLabelBackground: "#1e293b"
---
flowchart LR
    USER["👤 Visiteur"]
    CF["<b>CloudFront</b><br/>HTTPS obligatoire<br/>certificat *.cloudfront.net"]
    S3["<b>Bucket S3 privé</b><br/>fichiers du site<br/>lisible par CloudFront seul"]

    ADMIN["🛠️ Admin<br/>Terraform + Ansible"]
    EIP["<b>Elastic IP</b><br/>IP publique fixe"]

    subgraph VPC ["VPC 10.0.0.0/16 · subnet public 10.0.0.0/24"]
        EC2["<b>EC2 t3.micro</b><br/>Ubuntu 24.04 · Apache<br/>pare-feu UFW"]
    end

    KMS["🔑 <b>Clé KMS</b><br/>chiffre le bucket<br/>et les disques EC2"]

    USER -->|"① HTTPS"| CF -->|"lecture privée (OAC)"| S3
    ADMIN -->|"② SSH 22 · HTTP 80<br/>depuis son IP uniquement"| EIP --> EC2
    S3 -.- KMS
    EC2 -.- KMS

    classDef actor fill:#0f172a,stroke:#f8fafc,color:#f8fafc,stroke-width:2px
    classDef edge fill:#2e1065,stroke:#c4b5fd,color:#f8fafc,stroke-width:2px
    classDef storage fill:#083344,stroke:#67e8f9,color:#f8fafc,stroke-width:2px
    classDef compute fill:#431407,stroke:#fdba74,color:#f8fafc,stroke-width:2px
    classDef network fill:#1e293b,stroke:#94a3b8,color:#f8fafc,stroke-width:2px
    classDef security fill:#450a0a,stroke:#fca5a5,color:#f8fafc,stroke-width:2px

    class USER,ADMIN actor
    class CF edge
    class S3 storage
    class EC2 compute
    class EIP network
    class KMS security
    linkStyle default stroke:#cbd5e1,stroke-width:2px
```

Le schéma se lit en deux parcours :

1. **Le visiteur** ouvre le site en HTTPS sur CloudFront. CloudFront va chercher les fichiers dans le bucket S3, qui reste privé : personne d'autre ne peut le lire.
2. **L'administrateur** se connecte à l'EC2 par son Elastic IP, en SSH pour Ansible et en HTTP pour tester. Le Security Group n'accepte que son IP.

Les données du bucket et les disques de l'EC2 sont chiffrés avec la même clé KMS. Tout est créé par Terraform dans la région de Paris (`eu-west-3`).

## Schéma détaillé des dépendances

Ce schéma montre comment les ressources s'emboîtent et dépendent les unes des autres.

```mermaid
---
config:
  theme: dark
  themeVariables:
    fontSize: "18px"
    clusterBkg: "#1e1b4b"
    clusterBorder: "#a5b4fc"
    titleColor: "#f8fafc"
    lineColor: "#cbd5e1"
    edgeLabelBackground: "#1e293b"
---
flowchart LR
    USER["Visiteur<br/>navigateur"]
    ADMIN["Admin<br/>Terraform + Ansible"]

    subgraph AWS ["Compte AWS"]

        subgraph GLOBAL ["Hors VPC"]
            subgraph CF ["CloudFront<br/>HTTPS forcé · certificat par défaut"]
                OAC["OAC<br/>requêtes signées SigV4"]
            end

            KMS["Clé KMS<br/>rotation automatique"]

            subgraph S3 ["Bucket S3 privé<br/>s3-meditrack-ID"]
                POL["Bucket policy<br/>lecture CloudFront seul"]
                SSE["SSE-KMS · versioning<br/>accès public bloqué"]
                OBJ["Fichiers du site"]
            end
        end

        subgraph REGION ["Région eu-west-3 (Paris)"]
            subgraph VPC ["VPC 10.0.0.0/16"]
                IGW["Internet Gateway"]
                RT["Route 0.0.0.0/0 → IGW"]

                subgraph SUBNET ["Subnet public 10.0.0.0/24 · eu-west-3a"]
                    subgraph SG ["Security Group<br/>22 + 80 : IP admin uniquement"]
                        subgraph EC2 ["EC2 t3.micro · Ubuntu 24.04"]
                            WEB["Apache + site<br/>UFW · SSH par clé<br/>configuré par Ansible"]
                            EBS["EBS chiffrés<br/>racine + 20 Go + 2 Go"]
                        end
                    end
                end
            end
            EIP["Elastic IP"]
        end
    end

    USER -->|HTTPS| CF
    OAC -->|lecture| S3
    S3 -.->|chiffrement| KMS
    CF -.->|kms:Decrypt| KMS
    EBS -.->|chiffrement| KMS

    ADMIN -->|terraform apply| AWS
    ADMIN -->|SSH / Ansible| EIP
    ADMIN -->|HTTP 80 · test| EIP
    EIP --- EC2
    IGW --- RT
    RT --- SUBNET

    classDef edge fill:#2e1065,stroke:#c4b5fd,color:#f8fafc,stroke-width:2px,rx:12,ry:12
    classDef compute fill:#431407,stroke:#fdba74,color:#f8fafc,stroke-width:2px
    classDef server fill:#042f2e,stroke:#5eead4,color:#f8fafc,stroke-width:2px,rx:12,ry:12
    classDef storage fill:#083344,stroke:#67e8f9,color:#f8fafc,stroke-width:2px,rx:12,ry:12
    classDef security fill:#450a0a,stroke:#fca5a5,color:#f8fafc,stroke-width:2px,rx:12,ry:12
    classDef network fill:#1e293b,stroke:#94a3b8,color:#f8fafc,stroke-width:2px,rx:12,ry:12
    classDef actor fill:#0f172a,stroke:#f8fafc,color:#f8fafc,stroke-width:2px,rx:20,ry:20

    class CF edge
    class EC2 compute
    class WEB server
    class EBS,OBJ storage
    class S3 storage
    class OAC,POL,SSE,KMS,SG security
    class IGW,RT,EIP network
    class USER,ADMIN actor
    linkStyle default stroke:#cbd5e1,stroke-width:2px
```

## Déploiement

```mermaid
---
config:
  theme: dark
  themeVariables:
    fontSize: "18px"
---
flowchart LR
    T["<b>1 · Terraform</b><br/>init · plan · apply"]
    I["<b>Infrastructure AWS</b><br/>VPC · S3 · CloudFront · EC2 · KMS<br/>+ inventaire Ansible généré"]
    A["<b>2 · Ansible</b><br/>ansible-playbook web_serveur.yml"]
    W["<b>Serveur web prêt</b><br/>Apache · site · UFW · SSH par clé"]

    T --> I --> A --> W

    classDef command fill:#083344,stroke:#67e8f9,color:#f8fafc,stroke-width:2px,rx:10,ry:10
    classDef infra fill:#431407,stroke:#fdba74,color:#f8fafc,stroke-width:2px,rx:10,ry:10
    class T,A command
    class I,W infra
    linkStyle default stroke:#cbd5e1,stroke-width:2px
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
