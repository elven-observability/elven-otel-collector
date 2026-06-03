data "aws_ssm_parameter" "ami" {
  count = var.ami_id == null ? 1 : 0
  name  = var.ami_ssm_parameter_name
}

locals {
  name                = "${var.name_prefix}-${var.environment}"
  effective_ami_id    = coalesce(var.ami_id, try(data.aws_ssm_parameter.ami[0].value, null))
  should_create_key   = var.key_pair_name == null && var.key_pair_public_key != null && trimspace(var.key_pair_public_key) != ""
  effective_key_name  = var.key_pair_name != null ? var.key_pair_name : (local.should_create_key ? aws_key_pair.this[0].key_name : null)
  effective_public_ip = var.associate_eip ? false : var.associate_public_ip_address
}

resource "aws_key_pair" "this" {
  count = local.should_create_key ? 1 : 0

  key_name   = "${local.name}-key"
  public_key = var.key_pair_public_key
  tags       = var.tags
}

resource "aws_instance" "this" {
  ami                         = local.effective_ami_id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  associate_public_ip_address = local.effective_public_ip
  vpc_security_group_ids      = var.security_group_ids
  iam_instance_profile        = var.iam_instance_profile_name
  key_name                    = local.effective_key_name
  user_data_base64            = var.user_data_base64
  disable_api_termination     = var.disable_api_termination
  monitoring                  = var.enable_detailed_monitoring

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
    instance_metadata_tags      = "enabled"
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.root_volume_size_gib
    encrypted             = true
    kms_key_id            = var.ebs_kms_key_arn
    delete_on_termination = true
    tags                  = merge(var.tags, { Name = "${local.name}-root" })
  }

  tags = merge(var.tags, { Name = local.name })
}

resource "aws_eip" "this" {
  count = var.associate_eip ? 1 : 0

  domain = "vpc"
  tags   = merge(var.tags, { Name = "${local.name}-eip" })
}

resource "aws_eip_association" "this" {
  count = var.associate_eip ? 1 : 0

  instance_id   = aws_instance.this.id
  allocation_id = aws_eip.this[0].id
}
