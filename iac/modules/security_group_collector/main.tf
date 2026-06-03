locals {
  name = "${var.name_prefix}-${var.environment}"
}

resource "aws_security_group" "this" {
  name        = local.name
  description = "OpenTelemetry Collector ingress and egress"
  vpc_id      = var.vpc_id
  tags        = merge(var.tags, { Name = local.name })
}

resource "aws_vpc_security_group_ingress_rule" "otlp_grpc" {
  for_each = toset(var.otlp_ingress_cidr_blocks)

  security_group_id = aws_security_group.this.id
  description       = "OTLP gRPC from private allowlist"
  ip_protocol       = "tcp"
  from_port         = 4317
  to_port           = 4317
  cidr_ipv4         = can(regex(":", each.value)) ? null : each.value
  cidr_ipv6         = can(regex(":", each.value)) ? each.value : null
}

resource "aws_vpc_security_group_ingress_rule" "otlp_http" {
  for_each = toset(var.otlp_ingress_cidr_blocks)

  security_group_id = aws_security_group.this.id
  description       = "OTLP HTTP from private allowlist"
  ip_protocol       = "tcp"
  from_port         = 4318
  to_port           = 4318
  cidr_ipv4         = can(regex(":", each.value)) ? null : each.value
  cidr_ipv6         = can(regex(":", each.value)) ? each.value : null
}

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  for_each = toset(var.admin_ssh_cidrs)

  security_group_id = aws_security_group.this.id
  description       = "Optional SSH administration"
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = can(regex(":", each.value)) ? null : each.value
  cidr_ipv6         = can(regex(":", each.value)) ? each.value : null
}

locals {
  public_ingress_pairs = {
    for pair in setproduct(var.public_ingress_ports, var.public_ingress_ipv4_cidrs) :
    "${pair[0]}-${replace(pair[1], "/", "_")}" => {
      port = pair[0]
      cidr = pair[1]
    }
  }
}

resource "aws_vpc_security_group_ingress_rule" "public" {
  for_each = local.public_ingress_pairs

  security_group_id = aws_security_group.this.id
  description       = "Optional public ingress"
  ip_protocol       = "tcp"
  from_port         = each.value.port
  to_port           = each.value.port
  cidr_ipv4         = each.value.cidr
}

resource "aws_vpc_security_group_egress_rule" "ipv4_all" {
  security_group_id = aws_security_group.this.id
  description       = "Outbound IPv4"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "ipv6_all" {
  count = var.allow_ipv6_egress ? 1 : 0

  security_group_id = aws_security_group.this.id
  description       = "Outbound IPv6"
  ip_protocol       = "-1"
  cidr_ipv6         = "::/0"
}
