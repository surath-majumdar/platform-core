#!/usr/bin/env bash
set -euo pipefail

ENV="${1:-dev}"
TFVARS="environments/${ENV}.tfvars"
POLICY_REPO="git::https://github.com/${{ values.githubOwner }}/platform-governance-policies.git//policies/infra"

if [[ ! -f "$TFVARS" ]]; then
  echo "Error: Environment file '$TFVARS' not found."
  exit 1
fi

echo "1. Initializing Terraform for environment: ${ENV}..."
terraform init -input=false

echo "2. Generating Terraform Plan (${TFVARS})..."
terraform plan -var-file="$TFVARS" -out=tfplan.binary -input=false
terraform show -json tfplan.binary > tfplan.json

echo "3. Running Centralized FinOps Governance Gate (OPA/Conftest)..."
conftest test tfplan.json --update "$POLICY_REPO"

echo "4. Policies Passed! Applying Infrastructure to OrbStack Kubernetes..."
terraform apply -auto-approve tfplan.binary

rm -f tfplan.binary tfplan.json