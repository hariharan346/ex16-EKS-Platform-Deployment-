output "cluster_name" {
  description = "The EKS cluster name"
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "The EKS cluster API server endpoint"
  value       = module.eks.cluster_endpoint
}

output "vpc_id" {
  description = "The VPC ID"
  value       = module.vpc.vpc_id
}

output "private_subnet_ids" {
  description = "The private subnets for EKS worker nodes"
  value       = module.vpc.private_subnet_ids
}

output "public_subnet_ids" {
  description = "The public subnets for EKS control plane"
  value       = module.vpc.public_subnet_ids
}

output "oidc_provider" {
  description = "The OIDC provider issuer URL without protocol"
  value       = module.eks.oidc_provider
}

output "oidc_provider_arn" {
  description = "The ARN of the OIDC Provider"
  value       = module.eks.oidc_provider_arn
}

output "node_group_name" {
  description = "The EKS Node Group name"
  value       = module.eks.node_group_name
}

output "autoscaler_role_arn" {
  description = "IAM Role ARN for the Cluster Autoscaler"
  value       = module.eks.autoscaler_role_arn
}

output "cluster_iam_role_arn" {
  description = "IAM Role ARN for EKS cluster"
  value       = module.eks.cluster_iam_role_arn
}

output "node_iam_role_arn" {
  description = "IAM Role ARN for worker nodes"
  value       = module.eks.node_iam_role_arn
}
