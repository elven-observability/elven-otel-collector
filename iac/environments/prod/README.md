# Production Collector Environment

Deploys one OpenTelemetry Collector on EC2.

## Before Running

1. Run `../../bootstrap` or provide an existing S3 backend.
2. Copy `backend.hcl.example` to `backend.hcl`.
3. Copy `terraform.tfvars.example` to `terraform.tfvars`.
4. Confirm AWS account, region, VPC, subnet, backend, and credentials.

## Commands

```bash
terraform init -reconfigure -backend-config=backend.hcl
terraform validate
terraform plan -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars
```

## Important Inputs

- `aws_account_id`: account guardrail.
- `vpc_id` and `subnet_id`: existing network target.
- `vpc_cidr_blocks`: OTLP ingress allowlist. Empty means selected VPC primary CIDR.
- `associate_eip`: attach an Elastic IP for direct outbound internet.
- `ami_id`: optional pinned AMI. Null resolves Amazon Linux 2023 from AWS public SSM.
- `collector_image_tag` and `collector_image_digest`: update together.
- `loki_endpoint`: optional logs pipeline. Null disables logs.
- `collector_credentials_version`: bump to rotate SSM SecureString values.

## Post-Deploy Validation

```bash
terraform output
aws ssm describe-instance-information --region <region>
aws ssm start-session --target <instance-id> --region <region>
sudo systemctl status otelcol --no-pager
sudo journalctl -u otelcol -n 200 --no-pager
curl -sf http://127.0.0.1:13133
sudo docker ps --filter name=otelcol
```
