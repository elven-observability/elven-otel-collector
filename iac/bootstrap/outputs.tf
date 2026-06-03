output "terraform_state_bucket_name" {
  description = "Terraform remote state bucket name."
  value       = aws_s3_bucket.terraform_state.id
}

output "terraform_state_bucket_arn" {
  description = "Terraform remote state bucket ARN."
  value       = aws_s3_bucket.terraform_state.arn
}

output "terraform_state_kms_key_arn" {
  description = "KMS key ARN for state bucket encryption."
  value       = aws_kms_key.terraform_state.arn
}

output "backend_config_example" {
  description = "Suggested backend config values for environment stacks."
  value = {
    bucket       = aws_s3_bucket.terraform_state.id
    key          = "elven-otel-collector/prod/terraform.tfstate"
    region       = var.aws_region
    encrypt      = true
    kms_key_id   = aws_kms_key.terraform_state.arn
    use_lockfile = true
  }
}
