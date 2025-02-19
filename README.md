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

## Important Notes

- Always review the plan output before applying changes
- Keep your `terraform.tfvars` file secure and never commit it to version control
- Use workspaces for managing multiple environments
- Regularly update your Terraform version and provider versions

## Cleanup

To destroy the infrastructure:
```bash
terraform destroy
```
