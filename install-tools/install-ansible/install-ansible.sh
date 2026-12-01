#!/bin/bash

## Installation des dépendances
sudo apt update
sudo apt install -y wget gnupg

## Récupération de la clé GPG
wget -qO- "https://keyserver.ubuntu.com/pks/lookup?fingerprint=on&op=get&search=0x6125E2A8C77F2818FB7BD15B93C4A3FD7BB9C367" | sudo gpg --dearmor -o /usr/share/keyrings/ansible-archive-keyring.gpg

## Ajout du dépôt Ansible
echo "deb [signed-by=/usr/share/keyrings/ansible-archive-keyring.gpg] https://ppa.launchpadcontent.net/ansible/ansible/ubuntu noble main" | sudo tee /etc/apt/sources.list.d/ansible.list

## Installation d'Ansible
sudo apt update
sudo apt install -y ansible

## Vérification
ansible --version