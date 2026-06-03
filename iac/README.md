# IaC

Terraform source for the AWS EC2 OpenTelemetry Collector template.

## Layout

- `bootstrap/`: optional one-time state backend stack.
- `environments/prod/`: production collector environment.
- `modules/`: reusable modules.
- `templates/`: cloud-init, systemd, and Collector config templates.

## Validation

```bash
terraform -chdir=iac fmt -recursive
terraform -chdir=iac/bootstrap init -backend=false
terraform -chdir=iac/bootstrap validate
terraform -chdir=iac/environments/prod init -backend=false
terraform -chdir=iac/environments/prod validate
```

Use `../README.md` for the full client runbook.
