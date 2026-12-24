# Claims Portal AWS infrastructure

Terraform for the Claims Portal development environment. The intake ticket is
in [`docs/requirements.md`](docs/requirements.md).

## Stage 4: repository and Terraform bootstrap

The `bootstrap/` configuration creates:

- A versioned, private S3 bucket with default encryption and a TLS-only bucket
  policy for Terraform state.
- A GitHub Actions OIDC provider and deploy role. The role can access only the
  configured Terraform state key and lock file; it has no permissions to
  create application infrastructure yet.

The sample app and network values in the intake are not confirmed requirements.
Confirm the AWS account, region, GitHub owner/repository, branch, bucket name,
and state key before applying. The state bucket and bootstrap state are
foundational resources; do not destroy them when tearing down temporary app
infrastructure.

### Prerequisites

- Terraform 1.10 or later.
- AWS CLI configured with a profile authorized to create S3 buckets, IAM roles,
  IAM policies, and IAM OIDC providers.
- A globally unique S3 bucket name and the GitHub repository details.

Check the AWS account for an existing GitHub Actions OIDC provider before
applying. If one exists, coordinate whether it should be imported or managed
outside this configuration; do not attempt to create a duplicate.

### Create the bootstrap resources

From the repository root, set your local AWS profile and verify the account
before proceeding:

```sh
export AWS_PROFILE=your-aws-profile
aws sts get-caller-identity
cd bootstrap
terraform init
terraform fmt -check
terraform validate
```

Review the plan, replacing every example value with confirmed values:

```sh
terraform plan \
  -var='aws_region=us-east-1' \
  -var='state_bucket_name=claims-dev-tfstate-your-unique-suffix' \
  -var='github_owner=YOUR_GITHUB_OWNER' \
  -var='github_repo=YOUR_GITHUB_REPOSITORY' \
  -var='github_branch=main' \
  -out=bootstrap.tfplan
```

Have a teammate review the plan, then apply that saved plan:

```sh
terraform apply bootstrap.tfplan
terraform output
```

The bootstrap state is initially local. To move it into the S3 bucket:

1. Copy `backend.hcl.example` to `backend.hcl`, and set the bucket and region
   to the values used above.
2. Add `backend "s3" {}` inside the `terraform` block in `versions.tf`.
3. Migrate and verify the state:

   ```sh
   terraform init -migrate-state -backend-config=backend.hcl
   terraform state list
   ```

Keep `backend.hcl` local; it is ignored by Git. Protect and back up the local
state file until migration is verified. The bucket's versioning provides
recovery for later remote state changes.

### CI checks

The GitHub Actions workflow runs Terraform formatting and validation without
AWS credentials. It does not apply changes. Use the review-and-apply process
above for the bootstrap; configure a plan workflow and grant infrastructure
permissions only after the account, repo, state layout, and required resources
are approved.

## Later stages

Build network, data, compute, and monitoring in separate reviewed changes.
Use the same Terraform code with environment-specific values for test and prod,
with a change request and approved deployment window. Tear down temporary
application resources after testing, but retain the state bucket and its
bootstrap state.
