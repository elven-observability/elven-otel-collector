variable "name_prefix" {
  description = "Resource name prefix."
  type        = string
}

variable "environment" {
  description = "Environment name."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID."
  type        = string
}

variable "otlp_ingress_cidr_blocks" {
  description = "CIDR blocks allowed to reach OTLP ports."
  type        = list(string)
}

variable "admin_ssh_cidrs" {
  description = "CIDR blocks allowed to reach SSH."
  type        = list(string)
  default     = []
}

variable "public_ingress_ports" {
  description = "Optional public TCP ports."
  type        = list(number)
  default     = []
}

variable "public_ingress_ipv4_cidrs" {
  description = "IPv4 CIDRs allowed for optional public ports."
  type        = list(string)
  default     = []
}

variable "allow_ipv6_egress" {
  description = "Allow IPv6 outbound traffic."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to security group resources."
  type        = map(string)
  default     = {}
}
