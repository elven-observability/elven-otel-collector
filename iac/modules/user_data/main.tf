locals {
  collector_image = "otel/opentelemetry-collector-contrib:${var.collector_image_tag}@${var.collector_image_digest}"

  collector_config = templatefile("${path.module}/../../templates/otelcol-config.yaml.tmpl", {
    tempo_endpoint = var.tempo_endpoint
    mimir_endpoint = var.mimir_endpoint
    loki_endpoint  = var.loki_endpoint
  })

  collector_service = templatefile("${path.module}/../../templates/otelcol.service.tmpl", {
    aws_region               = var.aws_region
    tenant_id_parameter_name = var.tenant_id_parameter_name
    api_token_parameter_name = var.api_token_parameter_name
    collector_image          = local.collector_image
  })

  user_data = templatefile("${path.module}/cloud-init.sh.tmpl", {
    collector_config  = local.collector_config
    collector_service = local.collector_service
  })
}
