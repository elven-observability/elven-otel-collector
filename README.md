# Elven Observability AWS OTel Collector Template

Terraform template for deploying one OpenTelemetry Collector on AWS EC2 so client applications can send OTLP telemetry to Elven Observability.

This repository is intentionally generic. Copy it into a client-owned repository, fill in the client AWS account, VPC, subnet, backend, and credentials, run a plan, then let the client apply from their own account.

## What It Creates

```mermaid
flowchart LR
  app["Applications, SDKs, agents"] -->|"OTLP gRPC 4317 / HTTP 4318"| sg["Security group"]
  sg --> ec2["EC2 Amazon Linux 2023"]
  ec2 --> docker["otel/opentelemetry-collector-contrib"]
  docker -->|"traces"| tempo["Elven Tempo"]
  docker -->|"metrics"| mimir["Elven Mimir"]
  docker -. "optional logs" .-> loki["Elven Loki"]
  ec2 --> ssm["SSM Parameter Store"]
  ec2 --> kms["KMS"]
  r53["Optional private Route 53 DNS"] --> ec2
```

The production stack creates:

- One EC2 instance running the Collector in Docker under systemd.
- IAM role and instance profile for SSM Session Manager and read-only runtime secret access.
- Two SSM SecureString parameters for tenant id and API token.
- Optional customer-managed KMS keys for SSM secrets and EBS encryption.
- Encrypted `gp3` root volume.
- Security group with OTLP restricted to VPC CIDRs by default.
- Optional Elastic IP for environments without NAT or VPC endpoints.
- Optional private Route 53 record.

It does not create:

- VPC, subnets, route tables, NAT Gateway, VPC endpoints, ALB/NLB, or autoscaling.
- Application instrumentation.
- Public DNS.

## Repository Layout

- `iac/bootstrap/`: optional one-time S3/KMS backend bootstrap.
- `iac/environments/prod/`: production environment entrypoint.
- `iac/modules/`: reusable Terraform modules.
- `iac/templates/`: EC2 bootstrap, systemd, and Collector runtime templates.
- `examples/kubernetes/`: optional Kubernetes example. It is not used by the EC2 stack.

## Security Defaults

- Terraform state backend uses S3 versioning, public access block, bucket-owner-enforced ownership, TLS-only access, KMS encryption, and S3 native state locking.
- AWS provider supports `allowed_account_ids` to prevent accidental planning or apply in the wrong account.
- EC2 metadata requires IMDSv2.
- EBS is encrypted.
- SSH is closed by default. Use SSM Session Manager.
- OTLP ingress is private by default.
- Elastic IP is opt-in.
- Collector image is pinned by tag and digest.
- Runtime credentials are fetched from SSM at service start and are not exposed in Terraform outputs.
- Private keys, tfvars, backend config, local state, and generated secrets are ignored by Git.

## Requirements

- Terraform `>= 1.15.0, < 2.0.0`.
- AWS provider `~> 6.47`.
- AWS CLI configured for the target account.
- Existing VPC and subnet.
- Egress from the collector subnet to AWS APIs, Docker Hub or GHCR, and Elven endpoints.
- Permissions for EC2, IAM, SSM, KMS, Route 53 private zones, S3, and STS.

## Quick Start

1. Bootstrap remote state once, or use an existing backend:

```bash
cp iac/bootstrap/terraform.tfvars.example iac/bootstrap/terraform.tfvars
$EDITOR iac/bootstrap/terraform.tfvars
terraform -chdir=iac/bootstrap init
terraform -chdir=iac/bootstrap plan -var-file=terraform.tfvars
terraform -chdir=iac/bootstrap apply -var-file=terraform.tfvars
```

2. Create the prod backend config from the bootstrap output:

```bash
terraform -chdir=iac/bootstrap output backend_config_example
cp iac/environments/prod/backend.hcl.example iac/environments/prod/backend.hcl
$EDITOR iac/environments/prod/backend.hcl
terraform -chdir=iac/environments/prod init -reconfigure -backend-config=backend.hcl
```

3. Configure the collector:

```bash
cp iac/environments/prod/terraform.tfvars.example iac/environments/prod/terraform.tfvars
$EDITOR iac/environments/prod/terraform.tfvars
```

Prefer injecting secrets through environment variables or a CI secret store instead of writing them into `terraform.tfvars`:

```bash
export TF_VAR_tenant_id_value="tenant-id"
export TF_VAR_api_token_value="api-token"
```

4. Format, validate, plan, and apply:

```bash
terraform -chdir=iac fmt -recursive
terraform -chdir=iac/environments/prod validate
terraform -chdir=iac/environments/prod plan -var-file=terraform.tfvars
terraform -chdir=iac/environments/prod apply -var-file=terraform.tfvars
```

Do not apply in a client account until account ID, region, VPC, subnet, backend, and credentials are confirmed.

## Network Modes

Recommended private subnet mode:

```hcl
associate_eip               = false
associate_public_ip_address = false
```

Use this when the subnet has NAT Gateway or VPC endpoints for SSM, SSM Messages, EC2 Messages, KMS, and the outbound internet path required for Docker image pulls and Elven endpoints.

Direct public egress mode:

```hcl
associate_eip               = true
associate_public_ip_address = false
```

Use this only when the subnet has no NAT and direct outbound internet is approved.

OTLP ingress stays restricted by `vpc_cidr_blocks`. When `vpc_cidr_blocks = []`, the stack uses the selected VPC primary CIDR. Public ingress is disabled by default and `0.0.0.0/0` is rejected unless `allow_world_public_ingress = true` is explicitly set.

## Credentials And Rotation

The stack writes these SSM SecureString parameters:

- `tenant_id_parameter_name`
- `api_token_parameter_name`

The preferred input path is CI or shell environment variables:

```bash
export TF_VAR_tenant_id_value="..."
export TF_VAR_api_token_value="..."
export TF_VAR_collector_credentials_version=1
```

To rotate:

1. Update the secret values in the secret source.
2. Increment `collector_credentials_version`.
3. Run `terraform plan`.
4. Apply after checking the plan.
5. Restart `otelcol` through SSM if the instance should pick up credentials immediately.

```bash
sudo systemctl restart otelcol
```

`terraform.tfvars` is ignored by Git, but it is still sensitive if you put secrets in it.

## Collector Runtime

The collector receives:

- OTLP gRPC on `4317`.
- OTLP HTTP on `4318`.
- Host metrics from the EC2 host.

The collector exports:

- Traces to Tempo with retry and file-backed sending queue.
- Metrics to Mimir remote write with WAL and conservative single-consumer ordering.
- Logs to Loki only when `loki_endpoint` is not null.

The Collector image defaults to:

```text
otel/opentelemetry-collector-contrib:0.153.0@sha256:93aad750175cbf1a973ae1c5886c3371f4d800f61be25cdd26870b8441ffe9fa
```

Update the tag and digest together. Validate Collector config before rollout.

## Post-Deploy Checks

Use SSM Session Manager:

```bash
aws ssm describe-instance-information --region <region>
aws ssm start-session --target <instance-id> --region <region>
```

Inside the instance:

```bash
sudo systemctl status otelcol --no-pager
sudo journalctl -u otelcol -n 200 --no-pager
curl -sf http://127.0.0.1:13133
sudo docker ps --filter name=otelcol
sudo docker logs --tail 200 otelcol
sudo ss -ltnp | grep -E '4317|4318|13133'
sudo du -sh /var/lib/otelcol/*
```

Healthy local response:

```json
{"status":"Server available"}
```

## Rollback

For a bad Terraform plan:

```bash
terraform -chdir=iac/environments/prod plan -var-file=terraform.tfvars
```

Stop and correct the plan before apply.

For a bad Collector image or config after apply:

1. Restore the previous `collector_image_tag` and `collector_image_digest`.
2. Run `terraform plan`.
3. Apply the rollback.
4. Restart through SSM:

```bash
sudo systemctl restart otelcol
sudo journalctl -u otelcol -n 200 --no-pager
curl -sf http://127.0.0.1:13133
```

## Client Handoff Checklist

- AWS account ID confirmed in `aws_account_id`.
- Region, VPC ID, and subnet ID validated.
- Backend S3 bucket and KMS key created or provided.
- `backend.hcl` and `terraform.tfvars` exist locally but are not committed.
- `tenant_id_value` and `api_token_value` come from a safe secret source.
- SSH stays disabled unless a specific CIDR and public key are approved.
- `associate_eip` matches the client's subnet and egress model.
- `enable_private_dns` matches the client's Route 53 strategy.
- `loki_endpoint` is set only if logs will be sent through this collector.
- `terraform plan` is reviewed before apply.

## Validation Commands

```bash
terraform -chdir=iac fmt -recursive
terraform -chdir=iac/bootstrap init -backend=false
terraform -chdir=iac/bootstrap validate
terraform -chdir=iac/environments/prod init -backend=false
terraform -chdir=iac/environments/prod validate
```

For local convenience:

```bash
make validate TF=/opt/homebrew/bin/terraform
```
