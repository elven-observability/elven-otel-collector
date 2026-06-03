TF ?= terraform
BOOTSTRAP_DIR := iac/bootstrap
PROD_DIR := iac/environments/prod

.PHONY: fmt check init-bootstrap init-prod validate validate-bootstrap validate-prod plan-bootstrap plan-prod clean

fmt:
	$(TF) -chdir=iac fmt -recursive

check:
	$(TF) -chdir=iac fmt -check -diff -recursive

init-bootstrap:
	$(TF) -chdir=$(BOOTSTRAP_DIR) init -input=false

init-prod:
	$(TF) -chdir=$(PROD_DIR) init -reconfigure -backend-config=backend.hcl -input=false

validate: fmt validate-bootstrap validate-prod

validate-bootstrap:
	$(TF) -chdir=$(BOOTSTRAP_DIR) init -backend=false -input=false
	$(TF) -chdir=$(BOOTSTRAP_DIR) validate

validate-prod:
	$(TF) -chdir=$(PROD_DIR) init -backend=false -input=false
	$(TF) -chdir=$(PROD_DIR) validate

plan-bootstrap:
	$(TF) -chdir=$(BOOTSTRAP_DIR) plan -var-file=terraform.tfvars

plan-prod:
	$(TF) -chdir=$(PROD_DIR) plan -var-file=terraform.tfvars

clean:
	rm -rf $(BOOTSTRAP_DIR)/.terraform $(PROD_DIR)/.terraform
