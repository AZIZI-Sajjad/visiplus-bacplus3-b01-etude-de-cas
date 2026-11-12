# # Création de l'instance EC2
# resource "aws_instance" "srv_web_app" {
#   # ID de l'AMI Ubuntu récupérée plus haut
#   ami = data.aws_ami.ubuntu.id

#   # Type d'instance EC2
#   instance_type = "t3.micro"

#   # Nom de la clé SSH AWS à utiliser
#   key_name = var.var_key_name

#   subnet_id = aws_subnet.public.id

#   availability_zone = "eu-west-3a"

#  # Associe l'IP publique dynamique (Coût = 0$ quand destroy)
#  associate_public_ip_address = true
#   # Format Cloud-Init ultra-simplifié pour le hostname
#   user_data = <<-EOT
# #cloud-config
# hostname: ${local.lcl_ec2_hostname}
# EOT

#   # Tags de l'instance
#   tags = {
#     # Nom affiché dans AWS pour l'instance
#     Name = local.lcl_ec2_hostname
#   }
# }


# # EIP attachée à ec2 (srv_web_app) : IP publique fixe → DNS public stable utilisé comme origine CloudFront
# # domain = "vpc" : EIP allouée dans le scope VPC (remplace l'ancien argument vpc = true)
# #
# # Attributs générés automatiquement par AWS après création (lecture seule) :
# # public_ip  : IP publique de l'EIP (ex : 52.47.10.25)
# # public_dns : nom DNS de cette IP, forme ec2-x-x-x-x.<region>.compute.amazonaws.com
# #              (ex : ec2-52-47-10-25.eu-west-3.compute.amazonaws.com) → origine CloudFront (pas d'IP acceptée)

# resource "aws_eip" "eip_ec2" {
#   instance = aws_instance.srv_web_app.id
#   domain   = "vpc"
# }



# # resource "aws_kms_key" "main" {
# #   description             = "Main encryption key for ${var.environment}"
# #   deletion_window_in_days = 30
# #   enable_key_rotation     = true

# #   # Key policy controlling who can use and manage this key
# #   policy = jsonencode({
# #     Version = "2012-10-17"
# #     Statement = [
# #       {
# #         Sid    = "EnableRootAccountFullAccess"
# #         Effect = "Allow"
# #         Principal = {
# #           AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
# #         }
# #         Action   = "kms:*"
# #         Resource = "*"
# #       },
# #       {
# #         Sid    = "AllowKeyAdmins"
# #         Effect = "Allow"
# #         Principal = {
# #           AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
# #         }
# #         Action = [
# #           "kms:Create*",
# #           "kms:Describe*",
# #           "kms:Enable*",
# #           "kms:List*",
# #           "kms:Put*",
# #           "kms:Update*",
# #           "kms:Revoke*",
# #           "kms:Disable*",
# #           "kms:Get*",
# #           "kms:Delete*",
# #           "kms:ScheduleKeyDeletion",
# #           "kms:CancelKeyDeletion"
# #         ]
# #         Resource = "*"
# #       },
# #       {
# #         Sid    = "AllowKeyUsers"
# #         Effect = "Allow"
# #         Principal = {
# #           AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
# #         }
# #         Action = [
# #           "kms:Encrypt",
# #           "kms:Decrypt",
# #           "kms:ReEncrypt*",
# #           "kms:GenerateDataKey*",
# #           "kms:DescribeKey"
# #         ]
# #         Resource = "*"
# #       },
# #       {
# #         Sid    = "AllowKeyUsersGrantAccessForAWSResources"
# #         Effect = "Allow"
# #         Principal = {
# #           AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
# #         }
# #         Action = [
# #           "kms:CreateGrant",
# #           "kms:ListGrants",
# #           "kms:RevokeGrant"
# #         ]
# #         Resource = "*"
# #         Condition = {
# #           Bool = {
# #             "kms:GrantIsForAWSResource" = true
# #           }
# #         }
# #       }
# #     ]
# #   })

# #   tags = {
# #     Name        = "${var.environment}-main-key"
# #     Environment = var.var_environment
# #   }
# # }

# # resource "aws_kms_alias" "main" {
# #   name          = "alias/${var.environment}-main"
# #   target_key_id = aws_kms_key.main.key_id
# # }


# # resource "aws_ebs_volume" "vol1" {
# #   availability_zone = "eu-west-3a"
# #   # size = aws_instance.srv_web_app.arn
# #   size = 2
# #   # snapshot_id = 

# #   encrypted  = true
# #   # kms_key_id = data.aws_ebs_default_kms_key.current.key_arn
# #   kms_key_id = aws_kms_key.main.key_id
# #   # data.aws_ebs_default_kms_key.current.key_arn

# # }

# # resource "aws_volume_attachment" "ebs_att" {
# #   device_name = "/dev/sdb"
# #   volume_id   = aws_ebs_volume.vol1.id
# #   instance_id = aws_instance.srv_web_app.id
# # }
