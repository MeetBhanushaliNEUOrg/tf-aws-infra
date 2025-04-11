# td_aws_infra Setup Guide

## Prerequisites

- AWS CLI installed and configured
- Terraform (version >= 1.0.0)
- Valid AWS credentials with appropriate permissions

## Repository Structure

The repository contains the following Terraform configuration files:
- `provider.tf` - AWS provider configuration
- `variables.tf` - Variable declarations
- `main.tf` - Main infrastructure configuration
- `outputs.tf` - Output definitions
- `acm.tf` - SSL certificate configuration
- `secrets_manager.tf` - AWS Secrets Manager configuration

## Setup Instructions

1. Clone the repository:
```bash
git clone https://github.com/MeetBhanushaliNEUOrg/tf-aws-infra.git
cd td_aws_infra
```

2. Create a `terraform.tfvars` file in the root directory with the following content:
```hcl
# AWS Region
aws_region = "your-region"

# Environment
environment = "dev"

# Add other variables as defined in variables.tf
```

3. Initialize Terraform:
```bash
terraform init
```

4. Review the planned changes:
```bash
terraform plan
```

5. Apply the infrastructure:
```bash
terraform apply
```

## SSL Certificate Setup

The infrastructure includes automatic SSL certificate creation through AWS Certificate Manager (ACM) for your web application. The certificate is created and validated through DNS validation records in Route 53.

No manual import is needed as Terraform handles the certificate creation and validation automatically.

## KMS Encryption

This infrastructure uses AWS KMS keys with 90-day rotation for encrypting:
- EC2 EBS volumes
- RDS instances 
- S3 buckets
- Secrets Manager secrets (DB credentials)

## Database Password Management

Database credentials are automatically generated and stored in AWS Secrets Manager with KMS encryption. EC2 instances are configured to retrieve these credentials securely at runtime.

## Assignment 08: Key Management Service and SSL Certificates
 
This assignment enhances the infrastructure with AWS KMS for encryption and secure SSL certificates:
 
### AWS Key Management Service (KMS)
 
The infrastructure uses AWS KMS for encrypting sensitive data:
 
- Separate KMS keys for different resource types:
  - EC2 KMS key for EBS volume encryption
  - RDS KMS key for database encryption
  - S3 KMS key for object encryption
  - Secrets Manager KMS key for database credentials
 
- Key features:
  - Automated key rotation every 90 days using EventBridge rules
  - Unique key names with timestamp suffixes to prevent naming conflicts
  - Custom key policies for each key type following the principle of least privilege
  - Key aliases for easier identification
 
### Database Password Management
 
Database passwords are now stored and retrieved securely:
 
- Random password generation with URL-safe special characters
- Password stored in AWS Secrets Manager with KMS encryption
- EC2 instances retrieve database credentials at runtime
- User data script fetches credentials from Secrets Manager during instance boot
 
### SSL Certificate Implementation
 
Secure communication is implemented using SSL certificates:
 
- For dev environment:
  - AWS Certificate Manager (ACM) is used to provision certificates
  - Certificates are automatically validated using DNS validation
 
#### Importing SSL Certificate from Namecheap to AWS
 
To import a Namecheap SSL certificate to AWS Certificate Manager:
 
1. Download the SSL certificate files from Namecheap:
   - Certificate file (certificate.crt)
   - Private key file (private.key)
   - Certificate chain file (ca_bundle.crt)
 
2. Import the certificate using AWS CLI:
   ```bash
   aws acm import-certificate \
     --certificate fileb://certificate.crt \
     --private-key fileb://private.key \
     --certificate-chain fileb://ca_bundle.crt \
     --region us-east-1 \
     --profile demo
 

## Important Notes

- Always review the plan output before applying changes
- Keep your `terraform.tfvars` file secure and never commit it to version control
- Use workspaces for managing multiple environments
- Regularly update your Terraform version and provider versions
- The web application only accepts HTTPS requests, not HTTP

## Cleanup

To destroy the infrastructure:
```bash
terraform destroy
```
