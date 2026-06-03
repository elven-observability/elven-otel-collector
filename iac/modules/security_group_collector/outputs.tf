output "security_group_id" {
  description = "Collector security group ID."
  value       = aws_security_group.this.id
}
