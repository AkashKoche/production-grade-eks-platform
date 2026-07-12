output "admin_role_arn" {
  description = "ARN of the Terraform admin IAM role, assumed by downstream components"
  value       = aws_iam_role.admin.arn
}

output "ci_role_arn" {
  description = "ARN of the GitHub Actions CI IAM role"
  value       = aws_iam_role.ci.arn
}

output "developer_role_arn" {
  description = "ARN of the read-only developer IAM role"
  value       = aws_iam_role.developer.arn
}
