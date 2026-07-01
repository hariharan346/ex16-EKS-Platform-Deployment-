output "cluster_name" {
  description = "The EKS cluster name"
  value       = aws_eks_cluster.main.name
}

output "cluster_endpoint" {
  description = "The EKS cluster API server endpoint"
  value       = aws_eks_cluster.main.endpoint
}

output "cluster_security_group_id" {
  description = "The cluster security group ID"
  value       = aws_eks_cluster.main.vpc_config[0].cluster_security_group_id
}

output "oidc_provider" {
  description = "The OIDC provider issuer URL without protocol"
  value       = replace(aws_iam_openid_connect_provider.eks.url, "https://", "")
}

output "oidc_provider_arn" {
  description = "The ARN of the OIDC Provider"
  value       = aws_iam_openid_connect_provider.eks.arn
}

output "node_group_name" {
  description = "The EKS Node Group name"
  value       = aws_eks_node_group.main.node_group_name
}

output "autoscaler_role_arn" {
  description = "IAM Role ARN for the Cluster Autoscaler"
  value       = aws_iam_role.autoscaler.arn
}

output "cluster_iam_role_arn" {
  description = "IAM Role ARN for the EKS Cluster"
  value       = aws_iam_role.cluster.arn
}

output "node_iam_role_arn" {
  description = "IAM Role ARN for EKS worker nodes"
  value       = aws_iam_role.node.arn
}
