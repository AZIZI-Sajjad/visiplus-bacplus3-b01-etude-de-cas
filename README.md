# MediTrack 

# <span style="color:green; font-weight:bold">Schéma de l'infrastructure </span>

```mermaid
---
config:
  theme: dark
  themeVariables:
    fontSize: "18px"
    clusterBkg: "#431407"
    clusterBorder: "#fdba74"
    titleColor: "#f8fafc"
    lineColor: "#cbd5e1"
    edgeLabelBackground: "#1e293b"
---
flowchart LR
    CF["CloudFront"] -->|HTTPS| IGW

    subgraph VPC ["VPC sécurisé 10.0.0.0/16"]
        IGW["Internet Gateway"]
        subgraph PUB ["Subnet public 10.0.1.0/24"]
            subgraph SG ["Security Group<br/>80/443 + SSH admin uniquement"]
                subgraph EC2 ["EC2"]
                    WEB["Serveur web — si besoin<br/>Apache ou Nginx"]
                end
            end
        end
        subgraph PRIV ["Subnet privé 10.0.2.0/24"]
            NOINET["Aucun accès Internet direct"]
        end
    end

    IGW --> EC2
    EC2 ---|Volume attaché| EBS["Le stockage EBS est chiffré<br/>sur les instances EC2"]
    EC2 -->|Accès via API S3| S3["Le bucket S3 configuré pour héberger<br/>un site web statique"]

    classDef edge fill:#2e1065,stroke:#c4b5fd,color:#f8fafc,stroke-width:2px,rx:12,ry:12
    classDef compute fill:#431407,stroke:#fdba74,color:#f8fafc,stroke-width:2px
    classDef server fill:#042f2e,stroke:#5eead4,color:#f8fafc,stroke-width:2px,rx:12,ry:12
    classDef storage fill:#083344,stroke:#67e8f9,color:#f8fafc,stroke-width:2px,rx:12,ry:12
    classDef vpc fill:#0f172a,stroke:#86efac,color:#f8fafc,stroke-width:2px
    classDef subnet fill:#14532d,stroke:#86efac,color:#f8fafc,stroke-width:2px
    classDef sg fill:#450a0a,stroke:#fca5a5,color:#f8fafc,stroke-width:2px,stroke-dasharray:5 5
    classDef net fill:#1e293b,stroke:#86efac,color:#f8fafc,stroke-width:2px,rx:12,ry:12
    class CF edge
    class EC2 compute
    class WEB server
    class EBS,S3 storage
    class VPC vpc
    class PUB,PRIV subnet
    class SG sg
    class IGW,NOINET net
    linkStyle default stroke:#cbd5e1,stroke-width:2px,color:#f8fafc
```


# <span style="color:green; font-weight:bold">Process du déploiment </span>

```mermaid
---
config:
  theme: dark
  themeVariables:
    fontSize: "18px"
---
flowchart LR
    APPLY["<b>1 · Terraform</b><br/>Créer l’infrastructure<br/><br/>terraform init<br/>terraform plan<br/>terraform apply"]
    AWS["<b>Infrastructure AWS créée</b><br/>CloudFront · EC2 · EBS · S3"]
    ANSIBLE["<b>2 · Ansible</b><br/>Configurer le serveur web<br/><br/>ansible-playbook -i inventory.ini web.yml"]
    WEB["<b>Serveur web prêt</b><br/>EC2 · Apache ou Nginx installé et démarré"]

    APPLY --> AWS --> ANSIBLE --> WEB

    classDef command fill:#083344,stroke:#67e8f9,color:#f8fafc,stroke-width:2px,rx:10,ry:10
    classDef infra fill:#431407,stroke:#fdba74,color:#f8fafc,rx:10,ry:10
    class APPLY,ANSIBLE command
    class AWS,WEB infra
```

# <span style="color:green; font-weight:bold">CloudFront & EC2</span>

```mermaid
flowchart LR
    U["Utilisateur"] -->|"1. https://dxxxx.cloudfront.net"| CF["CloudFront"]
    CF -->|"2. Requête vers l'origine<br/>ec2-15-188-xx-xx.eu-west-3.compute.amazonaws.com"| EC2["EC2<br/>Nginx"]
    EC2 -->|"3. Page HTML"| CF
    CF -->|"4. Réponse + mise en cache"| U

    NOTE["EC2 est défini comme l'Origine de CloudFront
    =
    serveur où CloudFront<br/>va chercher le contenu à servir"]
    NOTE -.- EC2

    classDef note fill:#fef3c7,stroke:#f59e0b,color:#000,stroke-dasharray:5 5
    class NOTE note
    
    TXT["Dans le VPC, il faut activer le DNS dnas VPC avec : 
    enable_dns_hostnames = true.<br/>Sans cette option, l'EC2 n'a pas de nom DNS public (ec2-xx-xx...amazonaws.com),<br/>et CloudFront n'accepte pas une IP comme origine.<br/><br/>enable_dns_support est déjà à true par défaut, rien à faire dessus.<br/><br/>Pour l'origine S3, l'option ne sert à rien."]
```




##### <span style="color:#e6b800; font-weight:bold">VPC ➔ Subnet / IGW ➔ Route ➔ Association</span>

- [x] 1. Créer le VPC 
- [X] 2. Créer l'Internet Gateway et l'attacher au VPC
- [x] 3. Créer le subnet public
- [x] 4. Créer la table de routage 0.0.0.0/0 → IGW et l'associer au subnet public
- [x] 5. Créer le Security Group HTTPS (443)
- [x] 6. Créer l'EC2 dans le subnet public, avec une IP publique
- [ ] 7. Créer CloudFront avec le DNS public de l'EC2 comme origine




## <span style="color:#e6b800; font-weight:bold">CloudFront + EC2 en origine (Terraform)</span>

- [x] 1. Provider `us-east-1` aliasé si domaine perso.
- [x] 2. EC2 publique, serveur web et Elastic IP.
- [x] 3. Security group : 80/443 ouverts seulement à la prefix list CloudFront.
- [ ] 4. Origine : DNS public de l'EC2 (pas d'IP).
- [ ] 5. Distribution : `origin` (`custom_origin_config`), `default_cache_behavior`, `restrictions`, `viewer_certificate`.
- [ ] 6. Optionnel : certificat ACM us-east-1 et alias Route 53.
- [ ] 7. Output du `domain_name` de la distribution, `apply`, test `curl`.


# <span style="color:#e6b800; font-weight:bold">10-11-2026 : </span>
## À corriger

- [x] 1. Mettre le SG dans aws_vpc.main et supprimer data.aws_vpc.default
- [x] 2. Aligner le port du SG sur le protocole de l'origine CloudFront (80 si http-only), une seule règle prefix list par SG
- [x] 3. Corriger les descriptions du SG et renommer le SG (nom actuel : ec2)
- [x] 4. Renommer l'EIP load-balancer

## À ajouter à l'EC2

- [ ] 5. EBS chiffré
- [ ] 6. IMDSv2
- [ ] 7. Rôle IAM + instance profile

## À créer

- [ ] 8. Distribution CloudFront avec le DNS de l'EIP comme origine
- [ ] 9. Bucket S3 privé : Block Public Access, chiffrement, versioning
- [ ] 10. Upload des fichiers du site
- [ ] 11. OAC + origine S3 dans CloudFront
- [ ] 12. Bucket policy limitée à CloudFront
- [ ] 13. Outputs : URL CloudFront, IP et DNS de l'EIP

#### <span style="color:gray; font-weight:bold">Références</span>
```
https://cloudonaut.io/cloudfront-prefix-list-security-group/

https://kenzo0107.github.io/en/2022/02/10/cloudfront-managed-prefix/

https://oneuptime.com/blog/post/2026-02-12-prefix-lists-security-group-management/view

https://medium.com/globant/cdn-automation-with-aws-cloudfront-and-terraform-446060c013a7

https://github.com/chinmayto/terraform-aws-cloudfront-ec2

https://oneuptime.com/blog/post/2026-02-23-create-cloudfront-distribution-alb-origin-terraform/view


https://medium.com/@solanki.kishan007/terraform-vpc-with-public-and-privet-subnet-da9ff218fe99

https://blog.alphorm.com/configurer-passerelle-internet-aws-vpc


https://howto.novalagung.com/terraform-aws-ec2-internet-gateway-ssh


https://aws.amazon.com/fr/blogs/networking-and-content-delivery/limit-access-to-your-origins-using-the-aws-managed-prefix-list-for-amazon-cloudfront/


https://mermaid.ai/app/projects/b7637bb4-6230-4a0b-aa5c-1e4d83587fff/diagrams/1ee4f3bb-88af-4794-b4ae-89d4ad8a69aa/edit

https://registry.terraform.io/modules/terraform-aws-modules/cloudfront/aws/latest

https://cloudonaut.io/cloudfront-prefix-list-security-group/

https://oneuptime.com/blog/post/2026-02-23-how-to-implement-encryption-at-rest-with-terraform/view

https://oneuptime.com/blog/post/2026-02-12-kms-with-ebs-volume-encryption/view


```


