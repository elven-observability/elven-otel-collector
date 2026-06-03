output "zone_id" {
  description = "Private hosted zone ID."
  value       = local.zone_id
}

output "fqdn" {
  description = "Collector private FQDN."
  value       = aws_route53_record.collector.fqdn
}
