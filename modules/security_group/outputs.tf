output "security_group_id" {
  value = aws_security_group.main.id
}

output "load_balancer_sg_id" {
  value = aws_security_group.load_balancer.id
}