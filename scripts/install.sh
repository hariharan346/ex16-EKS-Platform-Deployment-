#!/usr/bin/env bash
set -e

# Setup absolute path to bin
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
export PATH="$PROJECT_ROOT/bin:$PATH"

echo "=== EKS Installation Script ==="
echo "Project Root: $PROJECT_ROOT"
echo "Using PATH: $PATH"

# 1. Initialize and Apply Dev Environment
echo "=== Step 1: Deploying Dev Environment Infrastructure ==="
cd "$PROJECT_ROOT/terragrunt/dev"
terragrunt init --terragrunt-non-interactive
terragrunt apply --terragrunt-non-interactive -auto-approve

# 2. Get Outputs
echo "=== Step 2: Retrieving Outputs ==="
CLUSTER_NAME=$(terragrunt output -json | python -c "import sys, json; print(json.load(sys.stdin)['cluster_name']['value'])")
ROLE_ARN=$(terragrunt output -json | python -c "import sys, json; print(json.load(sys.stdin)['autoscaler_role_arn']['value'])")
REGION="ap-south-1"

echo "Cluster Name: $CLUSTER_NAME"
echo "Autoscaler Role ARN: $ROLE_ARN"

# 3. Configure kubectl
echo "=== Step 3: Configuring kubeconfig ==="
aws eks update-kubeconfig --region $REGION --name $CLUSTER_NAME

# 4. Verify connectivity
echo "=== Step 4: Verifying cluster connectivity ==="
kubectl cluster-info
kubectl get nodes

# 5. Create namespaces
echo "=== Step 5: Applying Namespaces ==="
kubectl apply -f "$PROJECT_ROOT/kubernetes/namespaces.yaml"

# 6. Install Metrics Server
echo "=== Step 6: Installing Metrics Server ==="
kubectl apply -f "$PROJECT_ROOT/kubernetes/metrics-server/release.yaml"

# 7. Setup Cluster Autoscaler
echo "=== Step 7: Preparing Cluster Autoscaler manifest ==="
CA_TEMPLATE="$PROJECT_ROOT/kubernetes/cluster-autoscaler/release.yaml"
CA_TEMP="$PROJECT_ROOT/kubernetes/cluster-autoscaler/release_temp.yaml"

# Replace placeholders using Python
python -c "
with open('$CA_TEMPLATE', 'r') as f:
    content = f.read()
content = content.replace('AUTOSCALER_ROLE_ARN', '$ROLE_ARN')
content = content.replace('CLUSTER_NAME', '$CLUSTER_NAME')
with open('$CA_TEMP', 'w') as f:
    f.write(content)
"

echo "=== Step 8: Deploying Cluster Autoscaler ==="
kubectl apply -f "$CA_TEMP"
rm -f "$CA_TEMP"

# 8. Deploying Prod Environment
echo "=== Step 9: Deploying Prod Environment Infrastructure ==="
cd "$PROJECT_ROOT/terragrunt/prod"
terragrunt init --terragrunt-non-interactive
terragrunt apply --terragrunt-non-interactive -auto-approve

PROD_CLUSTER_NAME=$(terragrunt output -json | python -c "import sys, json; print(json.load(sys.stdin)['cluster_name']['value'])")
echo "Prod Cluster Name: $PROD_CLUSTER_NAME"
# Note: In a production setup, we'd also configure kubectl for prod cluster, but since dev cluster is where we validate the pods/autoscaler/metrics-server, we keep kubeconfig pointed to dev or prod as needed.

echo "=== Installation Completed Successfully! ==="
