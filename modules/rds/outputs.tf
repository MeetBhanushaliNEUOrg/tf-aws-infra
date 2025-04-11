output "local_user_data" {
  value = local.user_data
}

output "db_instance_address" {
  value = aws_db_instance.rds_instance.address
}

output "db_instance_port" {
  value = aws_db_instance.rds_instance.port
}