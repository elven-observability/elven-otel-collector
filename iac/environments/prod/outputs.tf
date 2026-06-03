output "instance_id" {
  description = "Collector EC2 instance ID."
  value       = module.collector.instance_id
}

output "instance_private_ip" {
  description = "Collector private IP."
  value       = module.collector.private_ip
}

output "instance_public_ip" {
  description = "Collector public IP when public addressing is enabled."
  value       = module.collector.public_ip
}

output "security_group_id" {
  description = "Collector security group ID."
  value       = module.security_group.security_group_id
}

output "iam_role_name" {
  description = "Collector IAM role name."
  value       = module.iam.role_name
}

output "tenant_id_parameter_name" {
  description = "SSM parameter name for tenant id."
  value       = aws_ssm_parameter.tenant_id.name
}

output "api_token_parameter_name" {
  description = "SSM parameter name for API token."
  value       = aws_ssm_parameter.api_token.name
}

output "collector_image" {
  description = "Fully pinned collector image reference rendered into systemd."
  value       = module.user_data.collector_image
}

output "collector_private_fqdn" {
  description = "Private Route 53 name when enable_private_dns=true."
  value       = var.enable_private_dns ? module.route53_private[0].fqdn : null
}

output "ssm_start_session_command" {
  description = "SSM Session Manager command for the collector instance."
  value       = "aws ssm start-session --region ${var.aws_region} --target ${module.collector.instance_id}"
}
