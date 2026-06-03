variable "aws_region" {
  description = "AWS region for bootstrap resources."
  type        = string

  validation {
    condition     = can(regex("^[a-z]{2}-[a-z]+-[0-9]$", var.aws_region))
    error_message = "aws_region must look like an AWS region, for example us-east-1."
  }
}

variable "aws_account_id" {
  description = "Optional AWS account ID guardrail. When set, the provider refuses to run against any other account."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition     = var.aws_account_id == null || can(regex("^[0-9]{12}$", var.aws_account_id))
    error_message = "aws_account_id must be a 12-digit AWS account ID when provided."
  }
}

variable "state_bucket_name" {
  description = "Globally unique S3 bucket name for Terraform remote state."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$", var.state_bucket_name))
    error_message = "state_bucket_name must be a valid S3 bucket name."
  }
}

variable "owner" {
  description = "Tag Owner value."
  type        = string
}

variable "cost_center" {
  description = "Tag CostCenter value."
  type        = string
}

variable "environment" {
  description = "Tag Environment value."
  type        = string
  default     = "prod"
}

variable "noncurrent_version_expiration_days" {
  description = "Number of days to retain noncurrent Terraform state object versions."
  type        = number
  default     = 365

  validation {
    condition     = var.noncurrent_version_expiration_days >= 30
    error_message = "Keep at least 30 days of noncurrent state object versions for rollback."
  }
}

variable "tags" {
  description = "Additional tags merged with mandatory tags."
  type        = map(string)
  default     = {}
}
