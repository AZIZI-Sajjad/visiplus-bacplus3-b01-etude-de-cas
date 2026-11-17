# Providers utilisés par le projet, avec une version fixée pour éviter les changements surprises.
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Connexion à AWS dans la région choisie (Paris par défaut).
# Les identifiants sont lus depuis l'AWS CLI (aws configure) ou les variables d'environnement.
provider "aws" {
  region = var.var_aws_region
}