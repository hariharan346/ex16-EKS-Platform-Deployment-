# Amazon EKS Platform

Build and deploy a production-ready Amazon EKS cluster platform manually using Terraform, Terragrunt, and Kubernetes manifests.

## Prerequisites
- AWS CLI configured with administrator credentials.
- Default AWS region set to `ap-south-1`.

---

## 1. How to Deploy (Manual Steps)

### Step 1.1: Deploy Dev Infrastructure
```bash
cd terragrunt/dev
terragrunt init
terragrunt apply -auto-approve
```

### Step 1.2: Deploy Prod Infrastructure
```bash
cd ../prod
terragrunt init
terragrunt apply -auto-approve
```

### Step 1.3: Connect kubectl
Link your kubectl to the newly deployed Dev EKS cluster:
```bash
aws eks update-kubeconfig --region ap-south-1 --name eks-dev-cluster
```

### Step 1.4: Create Namespaces
```bash
cd ../..
kubectl apply -f kubernetes/namespaces.yaml
```

### Step 1.5: Install Metrics Server
```bash
kubectl apply -f kubernetes/metrics-server/release.yaml
```

### Step 1.6: Deploy Cluster Autoscaler
1. Get the Autoscaler IAM Role ARN from the Dev Terragrunt outputs:
   ```bash
   cd terragrunt/dev
   terragrunt output autoscaler_role_arn
   ```
2. Open `kubernetes/cluster-autoscaler/release.yaml` and update the following placeholders:
   - Replace `AUTOSCALER_ROLE_ARN` with your actual role ARN output.
   - Replace `CLUSTER_NAME` with `eks-dev-cluster`.
3. Apply the Autoscaler manifest:
   ```bash
   kubectl apply -f kubernetes/cluster-autoscaler/release.yaml
   ```

---

## 2. How to Verify Manually

Verify the cluster status and workload health:

1. **Check Worker Nodes** (Verify 2 Ready nodes):
   ```bash
   kubectl get nodes
   ```
2. **Check Namespaces** (Verify `dev` and `prod` exist):
   ```bash
   kubectl get ns
   ```
3. **Check Metrics Collection** (Verify CPU/Memory stats are returned):
   ```bash
   kubectl top nodes
   ```
4. **Check Pod Health** (Verify all system pods are running):
   ```bash
   kubectl get pods -n kube-system
   ```

---

## 3. How to Clean Up (Manual Steps)

To avoid charges, completely delete the Kubernetes resources and AWS infrastructure:

1. **Delete Kubernetes Workloads**:
   ```bash
   kubectl delete -f kubernetes/namespaces.yaml --ignore-not-found=true
   kubectl delete -f kubernetes/metrics-server/release.yaml --ignore-not-found=true
   kubectl delete deployment/cluster-autoscaler -n kube-system --ignore-not-found=true
   ```
2. **Destroy Prod Infrastructure**:
   ```bash
   cd terragrunt/prod
   terragrunt destroy -auto-approve
   ```
3. **Destroy Dev Infrastructure**:
   ```bash
   cd ../dev
   terragrunt destroy -auto-approve
   ```
