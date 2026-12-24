variable "aws_region" {
  description = "AWS region for the state bucket."
  type        = string
}

variable "state_bucket_name" {
  description = "Globally unique name for the Terraform state bucket."
  type        = string

  validation {
    condition = (
      length(var.state_bucket_name) >= 3 &&
      length(var.state_bucket_name) <= 63 &&
      can(regex("^[a-z0-9][a-z0-9.-]*[a-z0-9]$", var.state_bucket_name)) &&
      !strcontains(var.state_bucket_name, "..")
    )
    error_message = "Use a 3–63 character S3 bucket name with lowercase letters, numbers, dots, or hyphens."
  }
}

variable "github_owner" {
  description = "GitHub user or organization that owns the repository."
  type        = string
}

variable "github_repo" {
  description = "GitHub repository name, without the owner."
  type        = string
}

variable "github_branch" {
  description = "Branch allowed to assume the deploy role."
  type        = string
  default     = "main"
}

variable "state_key" {
  description = "Object key for the future dev environment Terraform state."
  type        = string
  default     = "claims-dev/terraform.tfstate"

  validation {
    condition = (
      length(var.state_key) > 0 &&
      !startswith(var.state_key, "/") &&
      strcontains(var.state_key, "/")
    )
    error_message = "state_key must be a non-empty, relative S3 object key that includes a path prefix."
  }
}
