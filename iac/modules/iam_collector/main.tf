data "aws_partition" "current" {}

locals {
  role_name          = "${var.name_prefix}-${var.environment}-role"
  instance_profile   = "${var.name_prefix}-${var.environment}-profile"
  policy_name        = "${var.name_prefix}-${var.environment}-runtime"
  ssm_parameter_arns = concat([var.tenant_id_parameter_arn, var.api_token_parameter_arn], var.additional_ssm_parameters)
}

data "aws_iam_policy_document" "assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "this" {
  name               = local.role_name
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
  tags               = var.tags
}

resource "aws_iam_instance_profile" "this" {
  name = local.instance_profile
  role = aws_iam_role.this.name
  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "ssm_managed" {
  role       = aws_iam_role.this.name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

data "aws_iam_policy_document" "runtime" {
  statement {
    sid    = "ReadCollectorParameters"
    effect = "Allow"

    actions = [
      "ssm:GetParameter",
      "ssm:GetParameters"
    ]

    resources = local.ssm_parameter_arns
  }

  statement {
    sid    = "DecryptCollectorParameters"
    effect = "Allow"

    actions = ["kms:Decrypt"]

    resources = [var.ssm_kms_key_arn]

    condition {
      test     = "StringEquals"
      variable = "kms:ViaService"
      values   = ["ssm.${var.aws_region}.amazonaws.com"]
    }
  }
}

resource "aws_iam_policy" "runtime" {
  name   = local.policy_name
  policy = data.aws_iam_policy_document.runtime.json
  tags   = var.tags
}

resource "aws_iam_role_policy_attachment" "runtime" {
  role       = aws_iam_role.this.name
  policy_arn = aws_iam_policy.runtime.arn
}
