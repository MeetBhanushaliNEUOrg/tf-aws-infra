output "db_security_group_id" {
  description = "ID of the database security group"
  value       = aws_security_group.db_sg.id
}

output "db_security_group_name" {
  description = "Name of the database security group"
  value       = aws_security_group.db_sg.name
} 