variable "custom_ami_id" {}
variable "environment" {}
variable "instance_type" {}
variable "security_group_id" {}
variable "iam_instance_profile" {}
variable "local_user_data" {}
variable "key_name" {}
variable "kms_key_id" {}

variable "db_hostname" {
  description = "Hostname of the database"
  type        = string
  default     = null
}

variable "db_port" {
  description = "Port of the database"
  type        = number
  default     = null
}

variable "db_name" {
  description = "Name of the database"
  type        = string
  default     = null
}

variable "db_username" {
  description = "Username for the database"
  type        = string
  default     = null
}

variable "db_password" {
  description = "Password for the database"
  type        = string
  sensitive   = true
  default     = null
}