# MediTrack 

# <span style="color:green; font-weight:bold">Schéma de l'infrastructure </span>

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
    ADMIN["Admin<br/>Terraform + Ansible<br/>navigateur"]

    subgraph AWS ["Compte AWS"]

        subgraph GLOBAL ["Hors VPC"]
            subgraph CF ["CloudFront<br/>HTTPS forcé · certificat par défaut"]
                OAC["OAC"]
            end

            KMS["Clé KMS<br/>aws_kms_key_ent"]

            subgraph S3 ["Bucket S3 privé<br/>s3-meditrack-ID"]
                POL["Bucket policy<br/>lecture CloudFront seul"]
                SSE["SSE-KMS · versioning<br/>accès public bloqué"]
                OBJ["Fichiers du site"]
            end
        end

        subgraph REGION ["Région eu-west-3"]
            subgraph VPC ["VPC 10.0.0.0/16"]
                IGW["Internet Gateway"]
                RT["Route 0.0.0.0/0 → IGW"]

                subgraph SUBNET ["Subnet public 10.0.1.0/24 · eu-west-3a"]
                    subgraph SG ["Security Group<br/>22 + 80 : IP admin · 443 : CloudFront"]
                        subgraph EC2 ["EC2 t3.micro"]
                            WEB["Apache + site<br/>configuré par Ansible"]
                            EBS["EBS chiffré<br/>root + 2 Go"]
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


```bash
cd visiplus-bacPlus3-b01-etude-de-cas
mkdir logs
terraform -chdir=terraform plan -var-file=aws.tfvars -out=tfplan
ls -al terraform/tfplan
terraform -chdir=terraform apply tfplan | tee logs/terraform-apply.log

nano -c ansible/inventory.ini
ansible-playbook -i ansible/inventory.ini ansible/web_serveur.yml --syntax-check
ansible-playbook -i ansible/inventory.ini ansible/web_serveur.yml --check

terraform -chdir=terraform destroy  -var-file=aws.tfvars -auto-approve
```
