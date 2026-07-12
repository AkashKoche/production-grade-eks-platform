module "network" {
  source = "./vpc"

  environment          = var.environment
  cluster_name         = var.cluster_name
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  tags                 = var.tags
}

module "aws_eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.0"

  cluster_name    = var.cluster_name
  cluster_version = var.cluster_version

  cluster_endpoint_public_access       = true
  cluster_endpoint_private_access      = true
  cluster_endpoint_public_access_cidrs = var.public_access_cidrs

  # Enable the modern EKS API access management instead of aws-auth configmap
  enable_cluster_creator_admin_permissions = true

  cluster_addons = {
    coredns    = { most_recent = true }
    kube-proxy = { most_recent = true }
    vpc-cni    = { most_recent = true }
    aws-ebs-csi-driver = {
      most_recent              = true
      service_account_role_arn = module.irsa_ebs_csi.iam_role_arn
    }
  }

  vpc_id     = var.vpc_id
  subnet_ids = var.subnet_ids

  eks_managed_node_groups = {
    general = {
      name           = "${var.cluster_name}-general-workers"
      min_size       = 3
      max_size       = 20
      desired_size   = 6
      instance_types = ["m5.xlarge", "m5a.xlarge"]
      capacity_type  = "ON_DEMAND"
      disk_size      = 100
      labels = {
        Environment = var.environment
        NodeType    = "system-critical"
      }
    }
    spot = {
      name           = "${var.cluster_name}-spot-workers"
      min_size       = 0
      max_size       = 50
      desired_size   = 2
      
      # FIXED: Swapped 'm5a.large' to 'm5a.xlarge' to match resource profiles (4 vCPU / 16GB RAM)
      instance_types = ["m5.xlarge", "m5a.xlarge", "m4.xlarge"]
      
      # FIXED: Explicitly set capacity type to SPOT
      capacity_type  = "SPOT"
      disk_size      = 100

      labels = {
        Environment = var.environment
        NodeType    = "stateless-workload"
      }

      # OPTIMIZED: Protects system applications by preventing them from scheduling on spot unless explicitly tolerated
      taints = {
        spot = {
          key    = "spot-instance"
          value  = "true"
          effect = "NO_SCHEDULE"
        }
      }
    }
  }

  access_entries = {
    platform_team = {
      principal_arn = var.admin_role_arn
      policy_association = {
        cluster_admin = {
          policy_arn   = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
          access_scope = { type = "cluster" }
        }
      }
    }
  }

  tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

module "irsa_ebs_csi" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role-for-service-account-eks"
  version = "~> 5.0"

  role_name             = "${var.cluster_name}-ebs-csi-driver"
  attach_ebs_csi_policy = true

  oidc_providers = {
    ex = {
      provider_arn               = module.aws_eks.oidc_provider_arn
      namespace_service_accounts = ["kube-system:ebs-csi-controller-sa"]
    }
  }
}
