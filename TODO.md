## Phase 1 : finir le Terraform

### S3
- [x] Créer le bucket (nom unique au niveau mondial)
- [x] Bloquer tout accès public au bucket
- [x] Activer le chiffrement du bucket (SSE-S3 ou ta clé KMS)
- [x] Activer le versioning (optionnel, mais utile à valoriser pour la question 5)
- [x] Prévoir l'upload des fichiers du site (`index.html`, CSS, images) avec le bon `content_type`
- [x] Ajouter sur `aws_s3_object.site_files` un `depends_on` vers la ressource de chiffrement du bucket
- [x] Rendre le nom du bucket unique dans le monde (ID de compte ou suffixe)
- [x] `force_destroy = true` (sinon `terraform destroy` échoue à cause du versioning)
- [x] Ajouter le CSS et les images du site dans `files/site/`

### CloudFront
- [x] Créer un OAC (Origin Access Control)
- [x] Créer la distribution avec le bucket S3 comme origine, rattachée à l'OAC
- [x] Définir `index.html` comme objet racine par défaut
- [x] Viewer protocol policy : forcer la redirection vers HTTPS
- [x] Certificat : celui par défaut de CloudFront (pas de domaine personnalisé)
- [x] Ajouter une bucket policy qui autorise uniquement cette distribution à lire le bucket
- [x] Ajouter dans la policy de la clé KMS du bucket l'autorisation pour CloudFront de déchiffrer

### Data sources
- [x] `data "aws_ami"` Ubuntu
- [x] `data "aws_ec2_managed_prefix_list"` CloudFront

### Réseau
- [x] VPC (CIDR en variable, DNS support et hostnames activés)
- [x] Subnet public dans le VPC, avec une zone de disponibilité fixée (variable)
- [x] Internet Gateway rattachée au VPC
- [x] Route table avec une route `0.0.0.0/0` vers l'IGW
- [x] Association de la route table au subnet

### Security Group
- [x] Rattaché au VPC créé (pas au VPC par défaut)
- [x] SSH (22) autorisé uniquement depuis ton IP en /32
- [x] HTTPS (443) autorisé uniquement depuis la prefix list CloudFront
- [x] Egress : tout sortant
- [x] Descriptions des règles conformes à ce qui est réellement autorisé

### EC2
- [x] Instance dans le subnet, avec le SG, l'AMI Ubuntu et ta clé SSH
- [x] Zone de disponibilité identique à celle du subnet (référence, pas valeur en dur)
- [x] Chiffrer le disque root (`root_block_device`)
- [x] EIP rattachée à l'instance

### EBS
- [x] Volume chiffré, avec une taille définie
- [x] Zone de disponibilité reprise de l'instance (référence)
- [x] Vérifier que le volume utilise bien ta clé KMS (`aws_kms_key.aws_kms_key_ent`)
- [x] Attachement du volume à l'instance (`/dev/sdf` à `/dev/sdp`)

### Outputs
- [x] URL CloudFront
- [x] IP publique (EIP) de l'EC2
- [x] Nom du bucket

### Nettoyage
- [x] Renommer la ressource `example`
- [x] Tags `Environment` / `ManagedBy` passés en variables
- [x] Une seule `data.aws_caller_identity`
- [x] Renommer `aws_kms_key.aws_caller_identity_ent_ent` en `aws_kms_key_ent`
- [x] Supprimer la ligne commentée avec l'ancien nom de la clé KMS dans `s3.tf`
- [x] Supprimer les blocs commentés une fois le réseau et l'EC2 refaits
- [x] Retirer le `/` final de `var_file_index_html` dans `aws.tfvars`
- [x] `aws.tfvars` dans le `.gitignore`, `aws.tfvars.example` commité

## Phase 2 : vérifier avant l'apply

```bash
terraform fmt -recursive
terraform validate
terraform plan -var-file=aws.tfvars -out=tfplan
```

- [x] Relire le plan
- [x] Le plan contient bien S3, CloudFront, OAC, la bucket policy, l'EC2, le VPC et KMS

## Phase 3 : apply

```bash
mkdir logs
terraform apply -var-file=aws.tfvars tfplan | tee logs/terraform-apply.log
# ou
terraform apply tfplan | tee logs/terraform-apply.log
```


- [ ] Sortie complète sauvegardée dans un fichier log (livrable de la question 4)
- [ ] Attendre que la distribution CloudFront soit déployée (ça prend plusieurs minutes)

## Phase 4 : tests (livrable de la question 4)

```bash
# OK 200
curl -I http://<url-cloudfront>
# OK 200
curl -I https://<url-cloudfront>
# Erreur 403
curl -I https://<bucket>.s3.eu-west-3.amazonaws.com/index.html

curl -I http://d10my3f94khv9u.cloudfront.net
curl -I http://d10my3f94khv9u.cloudfront.net
curl -I https://s3-meditrack-958523344456.s3.eu-west-3.amazonaws.com/index.html

curl -IL http://$(terraform output -raw output_bucket_name).s3.eu-west-3.amazonaws.com/index.html
curl -IL https://$(terraform output -raw output_bucket_name).s3.eu-west-3.amazonaws.com/index.html

curl -IL http://$(terraform output -raw output_cloudfront_url)
curl -IL https://$(terraform output -raw output_cloudfront_url)
ssh -i ~/.ssh/aws-ci-cd-deploy ubuntu@51.44.43.251
ssh -i ~/.ssh/aws-ci-cd-deploy ubuntu@$(terraform output -raw output_ec2_eip)

# Vérifier que les volumes sont chffrés
aws ec2 describe-volumes \
  --query 'Volumes[].[VolumeId,Size,Encrypted,KmsKeyId]' \
  --output table
```
![alt text](images/image.png)
![alt text](images/image-1.png)

- [x] `https://<url-cloudfront>` affiche le site
- [x] `http://<url-cloudfront>` redirige vers HTTPS (code 301)
- [x] L'URL directe du bucket S3 renvoie 403 (le bucket n'est pas public)
- [x] SSH vers l'EC2 depuis ton IP : OK
- [x] Volumes chiffrés dans la console EC2 → Volumes, avec la colonne Encrypted à « Yes »


## Phase 5 : Ansible (question 3)

- [ ] L'inventaire pointe vers l'EIP, récupérée depuis l'output Terraform
- [ ] Le playbook installe et démarre Nginx ou Apache
- [ ] Le playbook déploie les fichiers statiques dans le DocumentRoot
- [ ] UFW : deny par défaut, autoriser 22 et 443 (80 si besoin), puis activer
- [ ] Créer un utilisateur dédié, désactiver la connexion SSH root et l'authentification par mot de passe

```bash
ansible-playbook -i inventory.ini site.yml --check
ansible-playbook -i inventory.ini site.yml | tee logs/ansible-run.log
```

- [ ] Relancer le playbook : il doit être idempotent (`changed=0`)

## Phase 6 : livrables

- [ ] Question 1 : compte-rendu d'installation, avec l'utilisateur IAM et la politique de moindre privilège (VPC, EC2, S3, CloudFront, KMS)
- [ ] Question 2 : code commenté et README
- [ ] Question 4 : logs Terraform et Ansible, et l'URL CloudFront
- [ ] Question 5 : rapport PDF avec les captures (console S3, CloudFront, EC2, volumes chiffrés, site en HTTPS), section IAM / chiffrement / TLS
- [ ] Dépôt GitHub public : aucun secret, ni `tfvars`, ni `.tfstate`, ni clé SSH

```bash
terraform destroy  -var-file=aws.tfvars -auto-approve
terraform destroy -var-file=aws.tfvars
```

- [ ] `terraform destroy` après les captures, pour éviter les coûts


```
https://oneuptime.com/blog/post/2026-02-23-configure-s3-bucket-policies-in-terraform/view

https://builder.aws.com/content/3EnyRhyet5F5QPwophoYuMxnZxw/stop-making-your-s3-bucket-public-build-a-secure-static-website-with-cloudfront-route-53-and-terraform

https://oneuptime.com/blog/post/2026-02-12-fix-cloudfront-403-access-denied-s3-origin/view

https://registry.terraform.io/modules/terraform-aws-modules/cloudfront/aws/latest/examples/complete?tab=outputs

https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/cloudfront_distribution.html

https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/instance.html


```

# ANNEXE : 

## <span style="color:green; font-weight:bold">tfplan</span>
Photo du plan : `apply` applique exactement ce qui a été relu.  
Si AWS a changé depuis : `Saved plan is stale` → refaire le `plan -out`.  
À mettre dans `.gitignore`.  

```bash
terraform plan -var-file=aws.tfvars -out=tfplan
terraform apply tfplan
terraform show tfplan
```

<!-- ## À corriger
- [ ] Remettre dans le dossier les ressources absentes du dernier plan : VPC, subnet, IGW, route table et son association, SG, EC2, EIP
- [ ] Remettre `aws_ebs_volume`, `aws_volume_attachment`, `aws_kms_key.main` et `aws_kms_alias`
- [ ] Garder une seule `data.aws_caller_identity` (`current` ou `aws_caller_identity_ent`)
- [ ] Corriger aussi le tag `Environment = "production"` de la distribution CloudFront -->