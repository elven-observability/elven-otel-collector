output "instance_id" {
  description = "EC2 instance ID."
  value       = aws_instance.this.id
}

output "private_ip" {
  description = "EC2 private IP."
  value       = aws_instance.this.private_ip
}

output "public_ip" {
  description = "EC2 public IP when present."
  value       = var.associate_eip ? aws_eip.this[0].public_ip : aws_instance.this.public_ip
}

output "private_dns" {
  description = "EC2 private DNS name."
  value       = aws_instance.this.private_dns
}

output "key_pair_name" {
  description = "Effective EC2 key pair name."
  value       = local.effective_key_name
}
