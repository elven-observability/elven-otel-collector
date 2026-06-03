# SSH keys (optional)

This directory is intentionally empty in the template.

The recommended administration path is AWS Systems Manager Session Manager, without SSH.

If a client still needs SSH:

1. Generate the key locally outside Git.
2. Put only public key content in `ssh_public_key` or in `keys/otel-collector-prod.pub`.
3. Set `admin_ssh_cidrs` to specific administrator CIDRs.

Private keys, generated public keys, and environment-specific key material are ignored by Git.
