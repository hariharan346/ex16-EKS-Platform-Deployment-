# Amazon EKS Platform

Build a production-ready Amazon EKS cluster platform using Terraform, Terragrunt, and Kubernetes manifests.

## Prerequisites
- AWS CLI configured with administrator permissions.
- Default AWS region set to `ap-south-1`.

## How to Run

Deploy both Dev and Prod EKS environments automatically:
```bash
./scripts/install.sh
```

## How to Verify Manually

Verify cluster health and deployed components:

1. **Configure kubeconfig**:
   ```bash
   aws eks update-kubeconfig --region ap-south-1 --name eks-dev-cluster
   ```
2. **Check Worker Nodes** (Should show 2 Ready nodes):
   ```bash
   kubectl get nodes
   ```
3. **Check Namespaces** (Should show dev and prod):
   ```bash
   kubectl get ns
   ```
4. **Check Metrics Server** (Should output CPU/Memory resource stats):
   ```bash
   kubectl top nodes
   ```
5. **Check Cluster Autoscaler** (Should show Running status):
   ```bash
   kubectl get pods -n kube-system -l app=cluster-autoscaler
   ```

To run all checks automatically, execute:
```bash
./scripts/validate.sh
```

## How to Clean Up

Destroy all created AWS infrastructure to avoid charges:
```bash
./scripts/cleanup.sh
```
# ex16-EKS-Platform-Deployment-
