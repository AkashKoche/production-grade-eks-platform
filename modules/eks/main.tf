# Call the official upstream AWS EKS provider module
module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.0"

  cluster_name    = var.cluster_name
  cluster_version = var.cluster_version

  # Security: Isolate cluster endpoint traffic safely
  cluster_endpoint_public_access  = true
  cluster_endpoint_private_access = true

  vpc_id     = var.vpc_id
  subnet_ids = var.private_subnets # Worker nodes sit securely in private space

  # Enable modern EKS Access Entries API
  enable_cluster_creator_admin_permissions = true

  cluster_addons = {
    coredns    = { most_recent = true }
    kube-proxy = { most_recent = true }
    vpc-cni    = { most_recent = true }
  }

  # Node Groups Blueprint configuration 
  eks_managed_node_groups = {
    general = {
      name           = "${var.cluster_name}-general"
      min_size       = 2
      max_size       = 10
      desired_size   = 3
      instance_types = ["m5.xlarge", "m5a.xlarge"]
      capacity_type  = "ON_DEMAND"
      disk_size      = 100

      labels = {
        Environment = var.environment
        NodeType    = "system"
      }
    }
    
    spot = {
      name           = "${var.cluster_name}-spot"
      min_size       = 0
      max_size       = 30
      desired_size   = 1
      instance_types = ["m5.xlarge", "m5a.xlarge", "m4.xlarge"]
      capacity_type  = "SPOT"
      disk_size      = 100

      labels = {
        Environment = var.environment
        NodeType    = "workload"
      }

      taints = {
        spot = {
          key    = "spot-instance"
          value  = "true"
          effect = "NO_SCHEDULE"
        }
      }
    }
  }

  tags = var.tags
}
