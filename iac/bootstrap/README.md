# Bootstrap Remote State

Creates the S3 and KMS backend used by environment stacks.

## Resources

- S3 bucket for Terraform state.
- KMS key and alias for state encryption.
- Versioning and lifecycle retention for noncurrent state versions.
- Public access block and bucket-owner-enforced ownership.
- Bucket policy denying insecure transport and non-KMS uploads.
- S3 native state locking through `use_lockfile = true` in the backend config.

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars
$EDITOR terraform.tfvars
terraform init
terraform plan -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars
terraform output backend_config_example
```

Use the output to fill `../environments/prod/backend.hcl`.

Do not commit `terraform.tfvars` or local state files.
