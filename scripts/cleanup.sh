#!/usr/bin/env bash
# Setup path to bin
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
export PATH="$PROJECT_ROOT/bin:$PATH"

echo "=== Destroying EKS Infrastructure ==="

# 1. Clean up K8s resources that might have created external AWS resources (like LoadBalancers)
echo "=== Step 1: Cleaning up Kubernetes Services and resources ==="
kubectl delete -f "$PROJECT_ROOT/kubernetes/namespaces.yaml" --ignore-not-found=true || true
kubectl delete -f "$PROJECT_ROOT/kubernetes/metrics-server/release.yaml" --ignore-not-found=true || true
kubectl delete deployment/cluster-autoscaler -n kube-system --ignore-not-found=true || true

# 2. Destroy Prod Infrastructure
echo "=== Step 2: Destroying Prod environment ==="
cd "$PROJECT_ROOT/terragrunt/prod"
terragrunt destroy --terragrunt-non-interactive -auto-approve || true

# 3. Destroy Dev Infrastructure
echo "=== Step 3: Destroying Dev environment ==="
cd "$PROJECT_ROOT/terragrunt/dev"
terragrunt destroy --terragrunt-non-interactive -auto-approve || true

echo "=== Cleanup completed successfully! ==="
