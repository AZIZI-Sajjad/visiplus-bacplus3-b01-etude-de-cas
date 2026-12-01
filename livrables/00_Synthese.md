# Synthèse

## Contexte

MediTrack est une PME du secteur médical. Ses déploiements se faisaient à la main, ce qui causait des retards et des erreurs, et la maintenance prenait beaucoup de temps. Pour GreenOps Solutions, j'ai automatisé le déploiement de son site MediTrack Online sur AWS avec Terraform et Ansible, en tenant compte des contraintes RGPD et HDS.

## Démarche

J'ai d'abord préparé le poste de travail : installation de Terraform, de l'AWS CLI et d'Ansible, puis création d'un utilisateur IAM dédié, limité aux seuls droits dont le projet a besoin.

Terraform crée ensuite toute l'infrastructure : le VPC, un bucket S3 privé qui contient le site, une distribution CloudFront qui le publie en HTTPS, une instance EC2 et une clé KMS pour le chiffrement. À la fin de l'`apply`, il écrit lui-même l'inventaire Ansible.

Ansible prend le relais sur l'EC2. Il installe Apache, copie le site, active le pare-feu UFW et durcit la configuration SSH.

J'ai terminé par les tests d'accès et la documentation des mesures de sécurité.

## Résultats

Le site est en ligne à l'adresse <https://d1ncprb7xvy6st.cloudfront.net>.

Terraform a créé les 29 ressources prévues sans erreur. Le playbook Ansible s'exécute sans échec et ne modifie plus rien quand on le relance (`changed=0`). Le site n'est accessible qu'en HTTPS : les requêtes HTTP sont redirigées. Le bucket et les disques de l'EC2 sont chiffrés avec une clé KMS dont la rotation est automatique. Le bucket n'est lisible que par CloudFront, et l'EC2 n'est joignable que depuis mon IP d'administration.

Le code est disponible sur GitHub : <https://github.com/AZIZI-Sajjad/visiplus-bacplus3-b01-etude-de-cas>.

## Architecture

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
