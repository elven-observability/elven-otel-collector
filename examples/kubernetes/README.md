# Kubernetes Example

This directory is an optional Kubernetes deployment example for teams that want the same Elven exporter pattern outside the AWS EC2 Terraform stack.

The canonical client template in this repository is `iac/`. Nothing in `iac/` depends on these manifests.

## Usage

```bash
cp secrets.env.example secrets.env
$EDITOR secrets.env
kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -
kubectl -n monitoring create secret generic elven-observability-credentials --from-env-file=secrets.env --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -k examples/kubernetes
kubectl -n monitoring rollout status deploy/opentelemetrycollector
```

Do not commit `secrets.env`. The file is ignored by Git.
