variable "cluster_name" {
  description = "The name of the EKS cluster"
  type        = string
}

variable "environment" {
  description = "The name of the environment (e.g. dev, prod)"
  type        = string
}

variable "vpc_id" {
  description = "The VPC ID where EKS will be deployed"
  type        = string
}

variable "private_subnet_ids" {
  description = "The private subnets for EKS worker nodes"
  type        = list(string)
}

variable "public_subnet_ids" {
  description = "The public subnets for EKS control plane (if public access is enabled)"
  type        = list(string)
}

variable "kubernetes_version" {
  description = "The Kubernetes version for EKS"
  type        = string
  default     = "1.30"
}

variable "instance_types" {
  description = "Instance types for node group"
  type        = list(string)
  default     = ["t3.medium"]
}

variable "desired_size" {
  description = "Desired number of worker nodes"
  type        = number
  default     = 2
}

variable "min_size" {
  description = "Minimum number of worker nodes"
  type        = number
  default     = 1
}

variable "max_size" {
  description = "Maximum number of worker nodes"
  type        = number
  default     = 3
}
