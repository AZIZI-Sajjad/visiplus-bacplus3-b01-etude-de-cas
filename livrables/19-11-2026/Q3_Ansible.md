# Question 3 – Automatisation de la configuration avec Ansible

La configuration de l'EC2 se trouve dans le dossier `ansible/` du dépôt. Le playbook `web_serveur.yml` appelle quatre rôles, chacun chargé d'une partie du travail.

```
ansible/
├── inventory.ini              généré par Terraform
├── web_serveur.yml            playbook principal
└── roles/
    ├── install-requirements   cache apt et outils d'administration
    ├── security               pare-feu UFW et durcissement SSH
    ├── copy_site_files        copie du site statique
    └── apache2                Apache et vhost du site
```

## 1. Le playbook

```yaml
- name: Configuration générale HomeLab
  hosts: all
  become: true
  vars:
    site_src_dir: "{{ playbook_dir }}/../files/site/"
    site_root: /var/www/html/{{ customer_name }}

  roles:
    - install-requirements
    - security # pare-feu UFW + SSH par clé uniquement
    - apache2  # meta (dépendance) : copy_site_files
```

Les rôles s'exécutent dans cet ordre : `install-requirements`, `security`, `copy_site_files`, puis `apache2`. `copy_site_files` n'apparaît pas dans le playbook car il est déclaré comme dépendance d'`apache2` (dans `roles/apache2/meta/main.yml`). Il passe donc toujours avant Apache.

## 2. Le serveur web

Le rôle `apache2` installe le paquet ; Apache démarre et s'active au démarrage du système dès l'installation. Le rôle dépose ensuite le vhost du site, généré à partir d'un template Jinja2 :

```apache
<VirtualHost *:80>
    ServerName {{ server_name | default(inventory_hostname) }}
    DocumentRoot {{ site_root }}
    LogLevel {{ apache_loglevel | default('warn') }}
    ErrorLog ${APACHE_LOG_DIR}/{{ server_name | default(inventory_hostname) }}.error.log
    CustomLog ${APACHE_LOG_DIR}/{{ server_name | default(inventory_hostname) }}.access.log combined
</VirtualHost>
```

Il désactive ensuite le site par défaut `000-default.conf` et active celui de MediTrack. Un handler redémarre Apache, mais seulement si l'un des sites a changé.

## 3. Le déploiement du site

Le rôle `copy_site_files` copie le dossier `files/site/` vers `/var/www/html/meditrack/`, qui sert de DocumentRoot au vhost. C'est le même dossier que celui envoyé par Terraform dans S3 : il n'existe qu'une seule version du site.

Les fichiers appartiennent à `root`, avec le groupe `www-data`. Ils sont en `0644` et les dossiers en `0755` : Apache peut lire le site, mais pas le modifier.

## 4. La sécurité du serveur

Le rôle `security` installe UFW. Il ouvre d'abord les ports 22 et 80, puis active le pare-feu en refusant par défaut tout le reste en entrée. Cet ordre compte : si UFW était activé avant l'ouverture du port 22, la connexion SSH d'Ansible serait coupée en pleine exécution.

UFW vient en complément du Security Group AWS. Le Security Group limite qui peut se connecter (mon IP uniquement), UFW limite les ports ouverts sur le système lui-même.

Côté SSH, le rôle dépose le fichier `/etc/ssh/sshd_config.d/10-meditrack.conf`, qui interdit la connexion en root et par mot de passe : on ne peut se connecter qu'avec la clé SSH. Un handler redémarre SSH seulement si ce fichier a changé.

## 5. Idempotence et vérifications

Le playbook utilise des modules Ansible (`apt`, `template`, `copy`, `ufw`) plutôt que des commandes shell. Les deux seules commandes, `a2dissite` et `a2ensite`, ne se relancent pas grâce à `removes` et `creates`. Résultat : un second passage n'affiche aucun changement (`changed=0`).

Avant de lancer le playbook pour de bon, je vérifie la syntaxe et je fais un essai à blanc :

```bash
ansible-playbook -i ansible/inventory.ini ansible/web_serveur.yml --syntax-check
ansible-playbook -i ansible/inventory.ini ansible/web_serveur.yml --check
```
