variable "aws_region" {
  description = "AWS region for deployment."
  type        = string

  validation {
    condition     = can(regex("^[a-z]{2}-[a-z]+-[0-9]$", var.aws_region))
    error_message = "aws_region must look like an AWS region, for example us-east-1."
  }
}

variable "aws_account_id" {
  description = "Target AWS account ID guardrail for this environment."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition     = var.aws_account_id == null || can(regex("^[0-9]{12}$", var.aws_account_id))
    error_message = "aws_account_id must be a 12-digit AWS account ID when provided."
  }
}

variable "environment" {
  description = "Environment name used for tags and naming."
  type        = string
  default     = "prod"
}

variable "vpc_id" {
  description = "Existing VPC ID."
  type        = string

  validation {
    condition     = can(regex("^vpc-[0-9a-f]+$", var.vpc_id))
    error_message = "vpc_id must be a valid VPC ID."
  }
}

variable "subnet_id" {
  description = "Existing subnet ID."
  type        = string

  validation {
    condition     = can(regex("^subnet-[0-9a-f]+$", var.subnet_id))
    error_message = "subnet_id must be a valid subnet ID."
  }
}

variable "vpc_cidr_blocks" {
  description = "CIDR blocks allowed on private OTLP ingress. Empty means the selected VPC primary CIDR."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for cidr in var.vpc_cidr_blocks : can(cidrhost(cidr, 0))])
    error_message = "Every vpc_cidr_blocks entry must be a valid IPv4 or IPv6 CIDR."
  }
}

variable "admin_ssh_cidrs" {
  description = "CIDR blocks allowed on SSH ingress. Keep empty and use SSM Session Manager."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for cidr in var.admin_ssh_cidrs : can(cidrhost(cidr, 0)) && cidr != "0.0.0.0/0" && cidr != "::/0"])
    error_message = "Every admin_ssh_cidrs entry must be a valid CIDR and SSH cannot be opened to the world."
  }
}

variable "public_ingress_ports" {
  description = "Optional public TCP ports exposed by the security group. Leave empty for private-only collector access."
  type        = list(number)
  default     = []

  validation {
    condition     = alltrue([for port in var.public_ingress_ports : port >= 1 && port <= 65535])
    error_message = "public_ingress_ports entries must be valid TCP ports."
  }

  validation {
    condition     = length(var.public_ingress_ports) == 0 || length(var.public_ingress_ipv4_cidrs) > 0
    error_message = "public_ingress_ipv4_cidrs must be set when public_ingress_ports is not empty."
  }
}

variable "public_ingress_ipv4_cidrs" {
  description = "IPv4 CIDRs allowed to reach the supplied public TCP ports."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for cidr in var.public_ingress_ipv4_cidrs : can(cidrhost(cidr, 0))])
    error_message = "Every public_ingress_ipv4_cidrs entry must be a valid CIDR."
  }

  validation {
    condition     = var.allow_world_public_ingress || alltrue([for cidr in var.public_ingress_ipv4_cidrs : cidr != "0.0.0.0/0"])
    error_message = "public_ingress_ipv4_cidrs cannot include 0.0.0.0/0 unless allow_world_public_ingress is explicitly true."
  }
}

variable "allow_world_public_ingress" {
  description = "Explicit break-glass switch that allows 0.0.0.0/0 in public_ingress_ipv4_cidrs."
  type        = bool
  default     = false
}

variable "key_pair_name" {
  description = "Existing EC2 key pair name for SSH. Usually null because SSM is preferred."
  type        = string
  default     = null
  nullable    = true
}

variable "ssh_public_key" {
  description = "Optional SSH public key content. If null, prod tries keys/otel-collector-prod.pub."
  type        = string
  default     = null
  nullable    = true
}

variable "ami_id" {
  description = "Optional pinned AMI ID. Pin this in production after initial validation."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition     = var.ami_id == null || can(regex("^ami-[0-9a-f]+$", var.ami_id))
    error_message = "ami_id must be null or a valid AMI ID."
  }
}

variable "ami_ssm_parameter_name" {
  description = "AWS public SSM parameter used when ami_id is null. Default is Amazon Linux 2023 arm64."
  type        = string
  default     = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-arm64"
}

variable "instance_type" {
  description = "EC2 instance type for collector."
  type        = string
  default     = "t4g.medium"
}

variable "root_volume_size_gib" {
  description = "Root volume size in GiB."
  type        = number
  default     = 40

  validation {
    condition     = var.root_volume_size_gib >= 30
    error_message = "root_volume_size_gib must be at least 30 GiB for Docker, collector WAL, and host metrics overhead."
  }
}

variable "collector_image_tag" {
  description = "OpenTelemetry Collector contrib image tag."
  type        = string
  default     = "0.153.0"
}

variable "collector_image_digest" {
  description = "Pinned collector image digest."
  type        = string
  default     = "sha256:93aad750175cbf1a973ae1c5886c3371f4d800f61be25cdd26870b8441ffe9fa"

  validation {
    condition     = can(regex("^sha256:[a-f0-9]{64}$", var.collector_image_digest))
    error_message = "collector_image_digest must be a sha256 digest (sha256:<64 hex chars>)."
  }
}

variable "associate_eip" {
  description = "Whether to allocate and attach Elastic IP for direct public egress."
  type        = bool
  default     = false
}

variable "associate_public_ip_address" {
  description = "Whether to assign an ephemeral public IPv4 address when associate_eip is false. Keep false for private subnets."
  type        = bool
  default     = false
}

variable "enable_private_dns" {
  description = "Whether to create/update a private Route 53 A record for the collector."
  type        = bool
  default     = false
}

variable "create_private_zone" {
  description = "Create a new private hosted zone. When false and enable_private_dns=true, private_zone_id must point to an existing zone."
  type        = bool
  default     = false
}

variable "private_zone_name" {
  description = "Private Route 53 zone name."
  type        = string
  default     = "elvenobservability.internal"
}

variable "private_zone_id" {
  description = "Optional existing private Route 53 hosted zone ID."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition     = var.private_zone_id == null || can(regex("^Z[A-Z0-9]+$", var.private_zone_id))
    error_message = "private_zone_id must be null or a valid Route 53 hosted zone ID."
  }

  validation {
    condition     = !var.enable_private_dns || var.create_private_zone || var.private_zone_id != null
    error_message = "private_zone_id is required when enable_private_dns=true and create_private_zone=false."
  }
}

variable "collector_record_name" {
  description = "Collector record short name."
  type        = string
  default     = "collector"
}

variable "tempo_endpoint" {
  description = "Tempo OTLP HTTP traces endpoint."
  type        = string

  validation {
    condition     = can(regex("^https://", var.tempo_endpoint))
    error_message = "tempo_endpoint must use https:// in this production template."
  }
}

variable "mimir_endpoint" {
  description = "Mimir remote write endpoint."
  type        = string

  validation {
    condition     = can(regex("^https://", var.mimir_endpoint))
    error_message = "mimir_endpoint must use https:// in this production template."
  }
}

variable "loki_endpoint" {
  description = "Optional Loki OTLP HTTP endpoint. When null, the logs pipeline is disabled."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition     = var.loki_endpoint == null || can(regex("^https://", var.loki_endpoint))
    error_message = "loki_endpoint must be null or use https://."
  }
}

variable "tenant_id_parameter_name" {
  description = "SSM parameter name storing TENANT_ID."
  type        = string

  validation {
    condition     = can(regex("^/[A-Za-z0-9_.\\-/]+$", var.tenant_id_parameter_name))
    error_message = "tenant_id_parameter_name must be an absolute SSM parameter path."
  }
}

variable "api_token_parameter_name" {
  description = "SSM parameter name storing API_TOKEN."
  type        = string

  validation {
    condition     = can(regex("^/[A-Za-z0-9_.\\-/]+$", var.api_token_parameter_name))
    error_message = "api_token_parameter_name must be an absolute SSM parameter path."
  }
}

variable "tenant_id_value" {
  description = "Tenant id value Terraform writes to SSM SecureString. Prefer TF_VAR or CI secrets over tfvars."
  type        = string
  sensitive   = true
}

variable "api_token_value" {
  description = "API token value Terraform writes to SSM SecureString. Prefer TF_VAR or CI secrets over tfvars."
  type        = string
  sensitive   = true
}

variable "collector_credentials_version" {
  description = "Write-only secret version. Increment to rotate SSM credential values."
  type        = number
  default     = 1

  validation {
    condition     = var.collector_credentials_version >= 1
    error_message = "collector_credentials_version must be greater than or equal to 1."
  }
}

variable "ssm_kms_key_arn" {
  description = "Optional KMS key ARN used to encrypt SSM SecureString parameters. If null, the stack creates one."
  type        = string
  default     = null
  nullable    = true
}

variable "ebs_kms_key_arn" {
  description = "Optional KMS key ARN used to encrypt EC2 root volume. If null, the stack creates one."
  type        = string
  default     = null
  nullable    = true
}

variable "disable_api_termination" {
  description = "Enable EC2 termination protection."
  type        = bool
  default     = true
}

variable "allow_ipv6_egress" {
  description = "Allow IPv6 outbound traffic (::/0)."
  type        = bool
  default     = false
}

variable "enable_detailed_monitoring" {
  description = "Enable EC2 detailed monitoring."
  type        = bool
  default     = true
}

variable "owner" {
  description = "Tag Owner value."
  type        = string
}

variable "cost_center" {
  description = "Tag CostCenter value."
  type        = string
}

variable "name_prefix" {
  description = "Resource name prefix."
  type        = string
  default     = "elven-otel-collector"
}

variable "tags" {
  description = "Additional tags."
  type        = map(string)
  default     = {}
}
