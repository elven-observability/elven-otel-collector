locals {
  normalized_zone_name = trimsuffix(var.zone_name, ".")
  fqdn                 = "${var.record_name}.${local.normalized_zone_name}"
  zone_id              = var.create_private_zone ? aws_route53_zone.this[0].zone_id : var.private_zone_id
}

resource "aws_route53_zone" "this" {
  count = var.create_private_zone ? 1 : 0

  name = local.normalized_zone_name

  vpc {
    vpc_id = var.vpc_id
  }

  tags = var.tags
}

resource "aws_route53_record" "collector" {
  zone_id = local.zone_id
  name    = local.fqdn
  type    = "A"
  ttl     = var.record_ttl
  records = [var.record_value]

  lifecycle {
    precondition {
      condition     = var.create_private_zone || var.private_zone_id != null
      error_message = "private_zone_id must be set when create_private_zone=false."
    }
  }
}
