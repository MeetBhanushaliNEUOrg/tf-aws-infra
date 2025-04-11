variable "environment" {}

variable "private_subnet_ids" {
  description = "List of private subnet IDs for the RDS subnet group"
  type        = list(string)
}

variable "db_security_group_id" {
  description = "ID of the security group for the RDS instance"
  type        = string
}

variable "db_identifier" {}

variable "db_engine" {
  description = "Database engine"
  type        = string
  default     = "postgres"
}

variable "db_engine_version" {
  description = "Version of the database engine"
  type        = string
  default     = "14"
}

variable "db_instance_class" {
  description = "Instance class for the RDS instance"
  type        = string
  default     = "db.t3.micro"
}

variable "allocated_storage" {
  description = "Allocated storage for the RDS instance in GB"
  type        = number
  default     = 20
}

variable "db_name" {}
variable "db_username" {}
variable "db_password" {}
variable "application_port" {}
variable "s3_bucket" {}
variable "ec2_s3_access_role" {}
variable "kms_key_id" {}

variable "aws_region" {
  description = "AWS region where resources are deployed"
  type        = string
  default     = "us-east-1"
}
