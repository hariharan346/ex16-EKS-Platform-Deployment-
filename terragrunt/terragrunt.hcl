remote_state {
  backend = "local"
  config = {
    path = "${get_parent_terragrunt_dir()}/../terraform/environments/${path_relative_to_include()}/terraform.tfstate"
  }
}

inputs = {
  aws_region = "ap-south-1"
}
