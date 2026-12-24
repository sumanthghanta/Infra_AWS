output "state_bucket_name" {
  description = "S3 bucket used for Terraform state."
  value       = aws_s3_bucket.terraform_state.id
}

output "deploy_role_arn" {
  description = "ARN for the GitHub Actions Terraform role."
  value       = aws_iam_role.terraform_deploy.arn
}

output "dev_state_key" {
  description = "S3 object key allowed to the GitHub Actions role."
  value       = var.state_key
}
