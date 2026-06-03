# Agent notes

This repository is an AWS Terraform template for a single OpenTelemetry Collector on EC2.

Treat these paths as source of truth:

- `iac/bootstrap/`: optional one-time S3/KMS backend bootstrap.
- `iac/environments/prod/`: production environment entrypoint.
- `iac/modules/`: reusable Terraform modules.
- `iac/templates/`: EC2 bootstrap, systemd, and Collector runtime templates.

Safety rules:

- Never commit real `terraform.tfvars`, `backend.hcl`, state files, private keys, or `secrets.env`.
- Prefer SSM Session Manager over SSH.
- Use `AWS_PROFILE=EO` only for local validation against Elven's AWS account when explicitly needed.
- Run `terraform -chdir=iac fmt -recursive`, `terraform validate` for both roots, and a real `plan` before suggesting apply.
- Do not apply this stack in a client account unless the target account ID, region, VPC, subnet, backend, and credentials are confirmed.
