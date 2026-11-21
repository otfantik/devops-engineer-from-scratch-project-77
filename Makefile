SHELL := /bin/bash
TERRAFORM_DIR := terraform
ANSIBLE_DIR := ansible
export YC_SERVICE_ACCOUNT_KEY_FILE := $(CURDIR)/$(ANSIBLE_DIR)/sa-key.json

TF_VAR_ssh_public_key ?=
export TF_VAR_ssh_public_key

.PHONY: secrets init fmt validate check-env plan apply destroy output clean \
        deps ping prepare deploy deploy-all monitoring

check-env:
	@test -n "$(TF_VAR_ssh_public_key)" || (echo "TF_VAR_ssh_public_key is not set" && exit 1)

secrets:
	cd $(ANSIBLE_DIR) && ansible-playbook render_tfvars.yml --vault-password-file .vault_pass

init: secrets
	cd $(TERRAFORM_DIR) && terraform init -backend-config=backend.hcl

fmt:
	cd $(TERRAFORM_DIR) && terraform fmt -recursive

validate:
	cd $(TERRAFORM_DIR) && terraform validate

plan: check-env init
	cd $(TERRAFORM_DIR) && terraform plan -out=tfplan

apply: plan
	cd $(TERRAFORM_DIR) && terraform apply tfplan

destroy: init
	cd $(TERRAFORM_DIR) && terraform destroy -auto-approve

output:
	cd $(TERRAFORM_DIR) && terraform output

deps:
	cd $(ANSIBLE_DIR) && ansible-galaxy collection install -r requirements.yml

ping:
	cd $(ANSIBLE_DIR) && ansible all -m ping

prepare:
	cd $(ANSIBLE_DIR) && ansible-playbook playbook.yml --tags prepare --vault-password-file .vault_pass

deploy:
	cd $(ANSIBLE_DIR) && ansible-playbook playbook.yml --tags deploy --vault-password-file .vault_pass

monitoring:
	cd $(ANSIBLE_DIR) && ansible-playbook playbook.yml --tags monitoring --vault-password-file .vault_pass

deploy-all:
	cd $(ANSIBLE_DIR) && ansible-playbook playbook.yml --vault-password-file .vault_pass

clean:
	rm -f $(TERRAFORM_DIR)/tfplan
	rm -rf $(TERRAFORM_DIR)/.terraform
	rm -f $(TERRAFORM_DIR)/.terraform.lock.hcl