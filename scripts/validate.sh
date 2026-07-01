#!/usr/bin/env bash
# Setup path to bin
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
export PATH="$PROJECT_ROOT/bin:$PATH"

echo "=== EKS Platform Validation ==="

echo "=== 1. Node Status ==="
kubectl get nodes

echo "=== 2. Namespace List ==="
kubectl get ns

echo "=== 3. Waiting for Metrics Server pods to be Ready ==="
kubectl rollout status deployment/metrics-server -n kube-system --timeout=180s || true

echo "=== 4. Waiting for Cluster Autoscaler pod to be Ready ==="
kubectl rollout status deployment/cluster-autoscaler -n kube-system --timeout=180s || true

echo "=== 5. Checking Node Metrics ==="
# Try top nodes up to 5 times since Metrics Server takes a minute to collect first stats
for i in {1..5}; do
  if kubectl top nodes; then
    echo "Metrics Server is successfully returning node stats."
    break
  fi
  echo "Waiting for Metrics Server to collect metrics (retry $i/5)..."
  sleep 15
done

echo "=== 6. Pods across all namespaces ==="
kubectl get pods -A

echo "=== 7. Deployments across all namespaces ==="
kubectl get deployments -A

echo "=== 8. Services across all namespaces ==="
kubectl get svc -A

echo "=== 9. Cluster Autoscaler logs (last 50 lines) ==="
kubectl logs -n kube-system -l app=cluster-autoscaler --tail=50

echo "=== 10. Checking for CrashLoopBackOff or Pending pods ==="
FAILED_PODS=$(kubectl get pods -A --field-selector=status.phase!=Running,status.phase!=Succeeded | grep -v "No resources found" || true)
if [ -n "$FAILED_PODS" ]; then
  echo "Warning: The following pods are not in Running or Succeeded status:"
  echo "$FAILED_PODS"
else
  echo "All pods are running or succeeded!"
fi

echo "=== Validation finished ==="
