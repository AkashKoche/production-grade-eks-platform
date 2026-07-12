# Read outputs dynamically from Component 01
data "terraform_remote_state" "backend" {
  backend = "s3"
  config = {
    bucket = "tf-shared-state-YOUR-BOOTSTRAP-ACCOUNT-ID"
    key    = "shared/remote-state/terraform.tfstate"
    region = "us-east-1"
  }
}

data "aws_region" "current" {}
data "aws_caller_identity" "current" {}

# Pass values into the template dynamically
resource "aws_iam_policy" "admin" {
  name        = "terraform-admin-policy"
  policy = templatefile("${path.module}/policies/terrraform-admin.json", { ... })
}

resource "aws_iam_policy" "read" {
  name        = "terraform-developer-read-policy"
  policy = templatefile("${path.module}/policies/terraform-read.json", { ... })
}
