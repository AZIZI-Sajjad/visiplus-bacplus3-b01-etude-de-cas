# Checklist tests – MediTrack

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
![alt text](../../images/image-2.png)
![alt text](../../images/image-3.png)
![alt text](../../images/image-4.png)
![alt text](../../images/image-5.png)
![alt text](../../images/image-6.png)
![alt text](../../images/image-7.png)
![alt text](../../images/image-16.png)
![alt text](../../images/image-17.png)

```bash
# Depuis terraform/
CF=$(terraform -chdir=terraform output -raw output_cloudfront_url)
BUCKET=$(terraform -chdir=terraform output -raw output_bucket_name)
EIP=$(terraform -chdir=terraform output -raw output_ec2_eip)
KEY=~/.ssh/aws-ci-cd-deploy

echo "$CF | $BUCKET | $EIP"
```
![alt text](../../images/image-8.png)


- [x]  CloudFront HTTP → 301 vers HTTPS
```bash
curl -IL http://$CF
```
![alt text](../../images/image-9.png)


- [x]  CloudFront HTTPS → 200
```bash
curl -IL https://$CF
```
![alt text](../../images/image-10.png)


- [x] S3 direct → 403
```bash
curl -IL https://$BUCKET.s3.eu-west-3.amazonaws.com/index.html
```


- [x] EC2 SSH → OK
```bash
ssh -i $KEY ubuntu@$EIP
```
![alt text](../../images/image-11.png)


- [x] EC2 HTTP → 200
```bash
curl -IL http://$EIP
```
![alt text](../../images/image-12.png)
![alt text](../../images/image-13.png)


- [x] EC2 HTTPS → TimeOut
```bash
curl -IL https://$EIP
```
![alt text](../../images/image-14.png)


- [ ] Volumes EBS → Encrypted = True
```bash
aws ec2 describe-volumes --query 'Volumes[].[VolumeId,Encrypted]' --output table
```
![alt text](../../images/image-15.png)