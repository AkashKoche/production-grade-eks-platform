# 1. Establish the Trust Anchor for GitHub Actions inside your AWS Account
resource "aws_iam_openid_connect_provider" "github" {
  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]
  

  thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1", "1c5876d7df3c7211540319a81400e261f88e4c30"]
}

# 2. Define the CI Execution Policy from your JSON directory
resource "aws_iam_policy" "ci_read" {
  name        = "terraform-ci-read-policy"
  description = "Read-only configurations for CI auditing"
  policy      = file("${path.module}/policies/terraform-read.json")
}

# 3. Create the GitHub Actions IAM Role
resource "aws_iam_role" "ci" {
  name = "github-actions-terraform"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = { 

          Federated = aws_iam_openid_connect_provider.github.arn 
        }
        Action    = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          }
          StringLike = {

            "token.actions.githubusercontent.com:sub" = "repo:YOUR_ORG/YOUR_REPO:ref:refs/heads/main"
          }
        }
      }
    ]
  })
}

# 4. Attach permissions to your CI Role
resource "aws_iam_role_policy_attachment" "ci_admin_attach" {
  role       = aws_iam_role.ci.name
  policy_arn = aws_iam_policy.admin.arn # Attaches the admin policy defined in admin-role.tf
}

resource "aws_iam_role_policy_attachment" "ci_read_attach" {
  role       = aws_iam_role.ci.name
  policy_arn = aws_iam_policy.ci_read.arn # Attaches your specific read-policy json
}
