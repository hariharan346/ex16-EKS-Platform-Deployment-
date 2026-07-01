include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../terraform//environments/prod"
}

inputs = {
  environment  = "prod"
  cluster_name = "eks-prod-cluster"
  vpc_cidr     = "10.20.0.0/16"
}
