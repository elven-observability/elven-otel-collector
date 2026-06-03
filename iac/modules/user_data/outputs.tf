output "user_data" {
  description = "Rendered cloud-init script."
  value       = local.user_data
}

output "user_data_base64" {
  description = "Base64-encoded cloud-init script for aws_instance.user_data_base64."
  value       = base64encode(local.user_data)
}

output "collector_image" {
  description = "Fully pinned collector image reference."
  value       = local.collector_image
}
