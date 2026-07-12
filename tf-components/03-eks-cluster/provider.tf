terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.50"
    }
  }
  
  # Tracks EKS cluster state inside the shared bucket
  backend "s3" {
    bucket         = "tf-shared-state-YOUR_ACCOUNT_ID"
    key            = "prod/eks-cluster/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "tf-shared-lock"
    encrypt        = true
  }
}

# Pull outputs dynamically from your Phase 2 Identity component
data "terraform_remote_state" "iam" {
  backend = "s3"
  config = {
    bucket = "tf-shared-state-YOUR_ACCOUNT_ID"
    key    = "shared/iam-roles/terraform.tfstate"
    region = "us-east-1"
  }
}

# The main provider assumes the admin role created in Phase 2
provider "aws" {
  region = "us-east-1"
  
  assume_role {
    role_arn     = data.terraform_remote_state.iam.outputs.admin_role_arn
    session_name = "TerraformEKSDeployment"
    external_id  = "terraform-state-access"
  }
}
