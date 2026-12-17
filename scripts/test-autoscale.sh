#!/usr/bin/env bash
set -euo pipefail

MANIFEST="$(dirname "$0")/../k8s/demo/inflate-deployment.yaml"
REPLICAS="${1:-6}"

echo "1. Applying inflate demo deployment..."
kubectl apply -f "${MANIFEST}"

echo "2. Scaling inflate to ${REPLICAS} replicas (1 vCPU + 1.5Gi each) to trigger Karpenter scale-out..."
kubectl scale deployment inflate -n default --replicas="${REPLICAS}"

echo "3. Waiting for pods to become Ready (Karpenter will provision EC2 NodeClaims)..."
kubectl rollout status deployment/inflate -n default --timeout=300s

echo "4. Current NodeClaims and Nodes:"
kubectl get nodeclaims
kubectl get nodes -L karpenter.sh/nodepool,node.kubernetes.io/instance-type,karpenter.sh/capacity-type

echo "5. Scaling inflate back to 0 to verify Karpenter consolidation (scale-in)..."
kubectl scale deployment inflate -n default --replicas=0
echo "Run 'kubectl get nodeclaims -w' to watch Karpenter terminate empty nodes after consolidateAfter."
