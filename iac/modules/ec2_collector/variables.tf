variable "name_prefix" {
  description = "Resource name prefix."
  type        = string
}

variable "environment" {
  description = "Environment name."
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID for the collector instance."
  type        = string
}

variable "ami_id" {
  description = "Optional pinned AMI ID."
  type        = string
  default     = null
  nullable    = true
}

variable "ami_ssm_parameter_name" {
  description = "AWS public SSM parameter used when ami_id is null."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
}

variable "root_volume_size_gib" {
  description = "Root volume size in GiB."
  type        = number
}

variable "ebs_kms_key_arn" {
  description = "KMS key ARN for root EBS encryption."
  type        = string
}

variable "iam_instance_profile_name" {
  description = "IAM instance profile name."
  type        = string
}

variable "security_group_ids" {
  description = "Security group IDs attached to the instance."
  type        = list(string)
}

variable "user_data_base64" {
  description = "Base64 encoded cloud-init user data."
  type        = string
}

variable "key_pair_name" {
  description = "Existing EC2 key pair name."
  type        = string
  default     = null
  nullable    = true
}

variable "key_pair_public_key" {
  description = "Optional public key content used to create a key pair."
  type        = string
  default     = null
  nullable    = true
}

variable "associate_eip" {
  description = "Whether to allocate and associate an Elastic IP."
  type        = bool
  default     = false
}

variable "associate_public_ip_address" {
  description = "Whether to assign an ephemeral public IPv4 address."
  type        = bool
  default     = false
}

variable "disable_api_termination" {
  description = "Enable EC2 termination protection."
  type        = bool
  default     = true
}

variable "enable_detailed_monitoring" {
  description = "Enable EC2 detailed monitoring."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags applied to EC2 resources."
  type        = map(string)
  default     = {}
}
