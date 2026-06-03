variable "aws_region" {
  description = "AWS region used in KMS via-service conditions."
  type        = string
}

variable "name_prefix" {
  description = "Resource name prefix."
  type        = string
}

variable "environment" {
  description = "Environment name."
  type        = string
}

variable "tenant_id_parameter_arn" {
  description = "SSM parameter ARN storing tenant id."
  type        = string
}

variable "api_token_parameter_arn" {
  description = "SSM parameter ARN storing API token."
  type        = string
}

variable "additional_ssm_parameters" {
  description = "Additional SSM parameter ARNs readable by the instance role."
  type        = list(string)
  default     = []
}

variable "ssm_kms_key_arn" {
  description = "KMS key ARN used to decrypt SSM SecureString parameters."
  type        = string
}

variable "tags" {
  description = "Tags applied to IAM resources."
  type        = map(string)
  default     = {}
}
