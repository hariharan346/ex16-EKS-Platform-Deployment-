include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../terraform//environments/dev"
}

inputs = {
  environment  = "dev"
  cluster_name = "eks-dev-cluster"
  vpc_cidr     = "10.10.0.0/16"
}
