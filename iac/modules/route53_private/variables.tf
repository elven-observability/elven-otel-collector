variable "create_private_zone" {
  description = "Create a new private hosted zone."
  type        = bool
}

variable "private_zone_id" {
  description = "Existing private hosted zone ID when create_private_zone=false."
  type        = string
  default     = null
  nullable    = true
}

variable "vpc_id" {
  description = "VPC ID associated with the private hosted zone."
  type        = string
}

variable "zone_name" {
  description = "Private hosted zone name."
  type        = string
}

variable "record_name" {
  description = "DNS A record short name."
  type        = string
}

variable "record_value" {
  description = "Private IPv4 value for the A record."
  type        = string
}

variable "record_ttl" {
  description = "TTL for the collector A record."
  type        = number
  default     = 60
}

variable "tags" {
  description = "Tags applied to Route 53 resources."
  type        = map(string)
  default     = {}
}
