output "cluster_name" {
  description = "The name given to the provisioned EKS cluster instance"
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "The secure URL link pointing directly to your Kubernetes API Server"
  value       = module.eks.cluster_endpoint
}

output "cluster_certificate_authority_data" {
  description = "The base64 encoded certificate data required to authenticate connections securely"
  value       = module.eks.cluster_certificate_authority_data
}

output "oidc_provider_arn" {
  description = "The ARN string pointing to the cluster's IAM OpenID Connect Provider token authority"
  value       = module.eks.oidc_provider_arn
}
