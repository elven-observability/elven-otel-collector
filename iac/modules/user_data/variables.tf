variable "aws_region" {
  description = "AWS region used by the instance to retrieve SSM parameters."
  type        = string
}

variable "tenant_id_parameter_name" {
  description = "SSM SecureString parameter name that stores tenant id."
  type        = string
}

variable "api_token_parameter_name" {
  description = "SSM SecureString parameter name that stores API token."
  type        = string
}

variable "collector_image_tag" {
  description = "OpenTelemetry Collector contrib image tag."
  type        = string
}

variable "collector_image_digest" {
  description = "Pinned digest (sha256:...) for the collector image."
  type        = string

  validation {
    condition     = can(regex("^sha256:[a-f0-9]{64}$", var.collector_image_digest))
    error_message = "collector_image_digest must be a sha256 digest (sha256:<64 hex chars>)."
  }
}

variable "tempo_endpoint" {
  description = "Tempo OTLP HTTP traces endpoint."
  type        = string
}

variable "mimir_endpoint" {
  description = "Mimir Prometheus remote write endpoint."
  type        = string
}

variable "loki_endpoint" {
  description = "Optional Loki OTLP HTTP endpoint. When null, the logs pipeline is disabled."
  type        = string
  default     = null
  nullable    = true
}
