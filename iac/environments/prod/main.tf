data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}
data "aws_vpc" "selected" {
  id = var.vpc_id
}

locals {
  default_ssh_public_key_path = "${path.module}/keys/otel-collector-prod.pub"
  effective_ssh_public_key    = var.ssh_public_key != null ? trimspace(var.ssh_public_key) : (fileexists(local.default_ssh_public_key_path) ? trimspace(file(local.default_ssh_public_key_path)) : null)
  otlp_ingress_cidr_blocks    = length(var.vpc_cidr_blocks) > 0 ? var.vpc_cidr_blocks : [data.aws_vpc.selected.cidr_block]

  tags = merge(var.tags, {
    ManagedBy   = "terraform"
    Project     = "elven-otel-collector"
    Environment = var.environment
    Owner       = var.owner
    CostCenter  = var.cost_center
  })
}

resource "aws_kms_key" "ssm" {
  count = var.ssm_kms_key_arn == null ? 1 : 0

  description             = "KMS key for ${var.name_prefix}-${var.environment} SSM SecureString parameters"
  deletion_window_in_days = 30
  enable_key_rotation     = true

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "EnableAccountAdministration"
        Effect = "Allow"
        Principal = {
          AWS = "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      }
    ]
  })
}

resource "aws_kms_alias" "ssm" {
  count = var.ssm_kms_key_arn == null ? 1 : 0

  name          = "alias/${var.name_prefix}-${var.environment}-ssm"
  target_key_id = aws_kms_key.ssm[0].key_id
}

resource "aws_kms_key" "ebs" {
  count = var.ebs_kms_key_arn == null ? 1 : 0

  description             = "KMS key for ${var.name_prefix}-${var.environment} EC2 root volume"
  deletion_window_in_days = 30
  enable_key_rotation     = true

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "EnableAccountAdministration"
        Effect = "Allow"
        Principal = {
          AWS = "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      }
    ]
  })
}

resource "aws_kms_alias" "ebs" {
  count = var.ebs_kms_key_arn == null ? 1 : 0

  name          = "alias/${var.name_prefix}-${var.environment}-ebs"
  target_key_id = aws_kms_key.ebs[0].key_id
}

locals {
  ssm_kms_key_arn = coalesce(var.ssm_kms_key_arn, try(aws_kms_key.ssm[0].arn, null))
  ebs_kms_key_arn = coalesce(var.ebs_kms_key_arn, try(aws_kms_key.ebs[0].arn, null))
}

resource "aws_ssm_parameter" "tenant_id" {
  name             = var.tenant_id_parameter_name
  description      = "Elven Observability tenant id for ${var.name_prefix}-${var.environment}"
  type             = "SecureString"
  key_id           = local.ssm_kms_key_arn
  tier             = "Standard"
  overwrite        = true
  value_wo         = var.tenant_id_value
  value_wo_version = var.collector_credentials_version
}

resource "aws_ssm_parameter" "api_token" {
  name             = var.api_token_parameter_name
  description      = "Elven Observability API token for ${var.name_prefix}-${var.environment}"
  type             = "SecureString"
  key_id           = local.ssm_kms_key_arn
  tier             = "Standard"
  overwrite        = true
  value_wo         = var.api_token_value
  value_wo_version = var.collector_credentials_version
}

module "iam" {
  source = "../../modules/iam_collector"

  aws_region                = var.aws_region
  name_prefix               = var.name_prefix
  environment               = var.environment
  tenant_id_parameter_arn   = aws_ssm_parameter.tenant_id.arn
  api_token_parameter_arn   = aws_ssm_parameter.api_token.arn
  ssm_kms_key_arn           = local.ssm_kms_key_arn
  additional_ssm_parameters = []
  tags                      = local.tags
}

module "security_group" {
  source = "../../modules/security_group_collector"

  name_prefix               = var.name_prefix
  environment               = var.environment
  vpc_id                    = var.vpc_id
  otlp_ingress_cidr_blocks  = local.otlp_ingress_cidr_blocks
  admin_ssh_cidrs           = var.admin_ssh_cidrs
  public_ingress_ports      = var.public_ingress_ports
  public_ingress_ipv4_cidrs = var.public_ingress_ipv4_cidrs
  allow_ipv6_egress         = var.allow_ipv6_egress
  tags                      = local.tags
}

module "user_data" {
  source = "../../modules/user_data"

  aws_region               = var.aws_region
  tenant_id_parameter_name = aws_ssm_parameter.tenant_id.name
  api_token_parameter_name = aws_ssm_parameter.api_token.name
  collector_image_tag      = var.collector_image_tag
  collector_image_digest   = var.collector_image_digest
  tempo_endpoint           = var.tempo_endpoint
  mimir_endpoint           = var.mimir_endpoint
  loki_endpoint            = var.loki_endpoint
}

module "collector" {
  source = "../../modules/ec2_collector"

  name_prefix                 = var.name_prefix
  environment                 = var.environment
  subnet_id                   = var.subnet_id
  ami_id                      = var.ami_id
  ami_ssm_parameter_name      = var.ami_ssm_parameter_name
  instance_type               = var.instance_type
  root_volume_size_gib        = var.root_volume_size_gib
  ebs_kms_key_arn             = local.ebs_kms_key_arn
  iam_instance_profile_name   = module.iam.instance_profile_name
  security_group_ids          = [module.security_group.security_group_id]
  user_data_base64            = module.user_data.user_data_base64
  key_pair_name               = var.key_pair_name
  key_pair_public_key         = local.effective_ssh_public_key
  associate_eip               = var.associate_eip
  associate_public_ip_address = var.associate_public_ip_address
  disable_api_termination     = var.disable_api_termination
  enable_detailed_monitoring  = var.enable_detailed_monitoring
  tags                        = local.tags
}

module "route53_private" {
  count  = var.enable_private_dns ? 1 : 0
  source = "../../modules/route53_private"

  create_private_zone = var.create_private_zone
  private_zone_id     = var.private_zone_id
  vpc_id              = var.vpc_id
  zone_name           = var.private_zone_name
  record_name         = var.collector_record_name
  record_value        = module.collector.private_ip
  tags                = local.tags
}
