# Question 4 – Déploiement, mise en production et test d'accessibilité

Le site est en ligne à l'adresse <https://dpbbw0wk0m5n4.cloudfront.net>.

Toutes les commandes se lancent depuis la racine du projet :

```bash
cd ~/git/visiplus-bacplus3-b01-etude-de-cas
```

Le déploiement suit toujours le même ordre : Terraform crée l'infrastructure (`init`, `plan`, `apply`), puis Ansible configure le serveur. Je termine par les tests d'accès.

## 1. Terraform

### 1.1 Initialisation

```bash
terraform -chdir=terraform init
```

Terraform récupère les providers `hashicorp/aws` (v6.73.0) et `hashicorp/local` (v2.9.1), dans les versions fixées par le fichier de verrouillage.

![](images/q4-01-terraform-init.png)

### 1.2 Fichier de variables

Je crée mon fichier de variables à partir du modèle :

```bash
cp terraform/aws.tfvars.example terraform/aws.tfvars
nano -c terraform/aws.tfvars
```

![](images/q4-02-copie-tfvars.png)

J'y renseigne les clés d'accès de `saz-technicien`, la région et mon IP d'administration en `/32`. Ce fichier reste sur mon poste ; il n'est jamais versionné.

![](images/q4-03-tfvars.png)

### 1.3 Plan

```bash
terraform -chdir=terraform plan -var-file=aws.tfvars -out=tfplan
```

J'enregistre le plan dans le fichier `tfplan`. Ainsi, l'`apply` appliquera exactement ce que j'ai relu, rien de plus.

![](images/q4-04-terraform-plan.png)

Le plan prévoit 29 créations, sans aucune modification ni suppression.

![](images/q4-05-plan-resume.png)

### 1.4 Apply

```bash
mkdir -p logs
terraform -chdir=terraform apply tfplan | tee logs/terraform-apply.log
```

![](images/q4-06-apply-debut.png)

Les 29 ressources sont créées (`Apply complete! Resources: 29 added, 0 changed, 0 destroyed`). Terraform affiche ensuite les trois sorties : le bucket `s3-meditrack-958523344456`, l'adresse CloudFront `dpbbw0wk0m5n4.cloudfront.net` et l'IP de l'EC2, `35.180.95.107`.

![](images/q4-07-apply-fin-outputs.png)

## 2. Ansible

### 2.1 Vérification de la syntaxe

```bash
ansible-playbook -i ansible/inventory.ini ansible/web_serveur.yml --syntax-check
```

![](images/q4-08-ansible-syntax-check.png)

### 2.2 Exécution

```bash
ansible-playbook -i ansible/inventory.ini ansible/web_serveur.yml
```

Au premier passage, le récapitulatif affiche `ok=14 changed=12 failed=0`. Le rôle `security` ouvre les ports 22 et 80, active UFW et interdit la connexion root et par mot de passe ; à la fin, les handlers redémarrent SSH et Apache.

![](images/q4-09-ansible-run.png)

### 2.3 Idempotence

Je relance la même commande. Cette fois, le récapitulatif affiche `ok=12 changed=0` : le serveur est déjà dans l'état voulu, Ansible n'a rien à modifier.

![](images/q4-10-ansible-idempotence.png)

## 3. Validation de la mise en production

### 3.1 Le site via CloudFront

`https://dpbbw0wk0m5n4.cloudfront.net` affiche le site MediTrack Online. La connexion est chiffrée par le certificat de CloudFront.

![](images/q4-11-site-cloudfront-https.png)

### 3.2 La redirection vers HTTPS

La distribution est configurée en `redirect-to-https` : une requête en HTTP reçoit un code `301`, qui renvoie le navigateur vers la même adresse en HTTPS. Je le vérifie avec `curl` :

```bash
curl -IL http://dpbbw0wk0m5n4.cloudfront.net    # 301, puis 200 en HTTPS
curl -IL https://dpbbw0wk0m5n4.cloudfront.net   # 200
```

### 3.3 Le serveur web de l'EC2

Depuis mon poste, `http://35.180.95.107` affiche le même site, servi cette fois par Apache.

![](images/q4-12-site-ec2-http.png)

En HTTPS, en revanche, l'EC2 ne répond pas (`ERR_TIMED_OUT`), car le port 443 n'est pas ouvert dans le Security Group. Pour le public, le seul accès en HTTPS passe par CloudFront.

![](images/q4-13-ec2-https-timeout.png)

## 4. Suppression de l'infrastructure

Une fois les tests et les captures terminés, je supprime l'infrastructure pour ne pas payer de ressources inutiles :

```bash
terraform -chdir=terraform destroy -var-file=aws.tfvars -auto-approve
```
