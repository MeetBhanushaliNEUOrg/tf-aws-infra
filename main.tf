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
}

module "iam" {
  source = "./modules/iam"

  environment = var.environment
  s3_bucket   = module.s3_bucket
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
  db_password          = var.db_password
  application_port     = var.application_port
  s3_bucket            = module.s3_bucket.bucket_name
  ec2_s3_access_role   = module.iam.ec2_s3_access_role
}

module "ec2" {
  source = "./modules/ec2"

  public_subnet_id     = module.subnets.public_subnet_ids[0]
  security_group_id    = module.security_group.security_group_id
  custom_ami_id        = var.custom_ami_id
  environment          = var.environment
  instance_type        = var.instance_type
  iam_instance_profile = module.iam.ec2_instance_profile_name
  local_user_data      = module.rds.local_user_data

  depends_on = [module.security_group]
}

module "cloudwatch" {
  source = "./modules/cloudwatch"

  environment = var.environment
}