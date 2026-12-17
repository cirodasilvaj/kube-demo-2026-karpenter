#!/usr/bin/env bash
set -euo pipefail

CLUSTER_NAME="${CLUSTER_NAME:-kube-demo-eks}"
AWS_REGION="${AWS_REGION:-us-east-1}"
ACTION="${1:-apply}"

ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
STATE_BUCKET="kube-demo-2026-tfstate-${ACCOUNT_ID}"
LOCK_TABLE="kube-demo-2026-tfstate-lock-${ACCOUNT_ID}"

cd "$(dirname "$0")/../terraform"

terraform init -input=false -reconfigure \
  -backend-config="bucket=${STATE_BUCKET}" \
  -backend-config="key=karpenter/terraform.tfstate" \
  -backend-config="region=${AWS_REGION}" \
  -backend-config="dynamodb_table=${LOCK_TABLE}"

case "${ACTION}" in
  plan)
    terraform plan -input=false -var="cluster_name=${CLUSTER_NAME}" -var="region=${AWS_REGION}"
    ;;
  apply)
    terraform apply -input=false -auto-approve -var="cluster_name=${CLUSTER_NAME}" -var="region=${AWS_REGION}"
    ;;
  destroy)
    terraform destroy -input=false -auto-approve -var="cluster_name=${CLUSTER_NAME}" -var="region=${AWS_REGION}"
    ;;
  *)
    echo "Usage: $0 [plan|apply|destroy]" >&2
    exit 1
    ;;
esac
