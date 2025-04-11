module "vpc" {
  source = "./modules/vpc"

  vpc_cidr    = var.vpc_cidr
  environment = var.environment
}

module "internet_gateway" {
  source = "./modules/internet_gateway"

  vpc_id      = module.vpc.vpc_id
  environment = var.environment
}

module "subnets" {
  source = "./modules/subnets"

  vpc_id               = module.vpc.vpc_id
  environment          = var.environment
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  igw_id               = module.internet_gateway.igw_id
}

module "security_group" {
  source = "./modules/security_group"

  vpc_id           = module.vpc.vpc_id
  environment      = var.environment
  application_port = var.application_port
}

module "s3_bucket" {
  source = "./modules/s3"

  environment = var.environment
  kms_key_id  = aws_kms_key.s3_kms_key_id.arn
}

module "iam" {
  source = "./modules/iam"

  environment        = var.environment
  s3_bucket          = module.s3_bucket
  ec2_kms_key_id     = aws_kms_key.ec2_kms_key_id.arn
  s3_kms_key_id      = aws_kms_key.s3_kms_key_id.arn
  rds_kms_key_id     = aws_kms_key.rds_kms_key_id.arn
  secrets_kms_key_id = aws_kms_key.secrets_kms_key_id.arn
}

module "db_security_group" {
  source = "./modules/db_security_group"

  vpc_id                = module.vpc.vpc_id
  environment           = var.environment
  db_port               = var.db_port
  app_security_group_id = module.security_group.security_group_id
}

module "rds" {
  source = "./modules/rds"

  environment          = var.environment
  private_subnet_ids   = module.subnets.private_subnet_ids
  db_security_group_id = module.db_security_group.db_security_group_id
  db_identifier        = var.db_identifier
  db_name              = var.db_name
  db_username          = var.db_username
  db_password          = random_password.db_password.result
  application_port     = var.application_port
  s3_bucket            = module.s3_bucket.bucket_name
  ec2_s3_access_role   = module.iam.ec2_s3_access_role
  kms_key_id           = aws_kms_key.rds_kms_key_id.arn
  aws_region           = var.aws_region
}

module "cloudwatch" {
  source = "./modules/cloudwatch"

  environment = var.environment
}

module "launch_template" {
  source = "./modules/launch_template"

  security_group_id    = module.security_group.security_group_id
  custom_ami_id        = var.custom_ami_id
  environment          = var.environment
  instance_type        = var.instance_type
  iam_instance_profile = module.iam.ec2_instance_profile_name
  local_user_data      = module.rds.local_user_data
  key_name             = var.key_name
  kms_key_id           = aws_kms_key.ec2_kms_key_id.arn
}