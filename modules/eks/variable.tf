variable "cluster_name" {
  type        = string
  description = "Name of the EKS Cluster"
}

variable "cluster_version" {
  type        = string
  default     = "1.29"
  description = "Kubernetes minor version to provision"
}

variable "vpc_id" {
  type        = string
  description = "The target VPC ID where EKS control plane components will sit"
}

variable "private_subnets" {
  type        = list(string)
  description = "A list of private subnet IDs where worker nodes will be launched"
}

variable "environment" {
  type        = string
  description = "Deployment environment stage boundary context"
}

variable "tags" {
  type        = map(string)
  description = "Global metadata tags applied to module resources"
  default     = {}
}
