variable "cluster_name" {
  type        = string
  description = "Name of the EKS Cluster"
}

variable "cluster_version" {
  type        = string
  default     = "1.29"
  description = "Kubernetes minor version"
}

variable "environment" {
  type        = string
  description = "Deployment environment (e.g., Production, Staging)"
}

variable "public_access_cidrs" {
  type        = list(string)
  description = "Whitelisted Public IPs allowed to reach the API server"
  default     = ["0.0.0.0/0"]
}

variable "admin_role_arn" {
  type        = string
  description = "The IAM Role ARN assigned Cluster Admin inside Kubernetes"
}

variable "vpc_cidr" {
  type        = string
  description = "Base CIDR block for the network architecture"
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for public load balancer entrypoints"
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for isolated secure worker nodes"
}

variable "tags" {
  type        = map(string)
  description = "Metadata classification system resource tags"
  default     = {}
}
