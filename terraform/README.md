# GitHub CI Runner on AWS CodeBuild - Terraform

This Terraform configuration creates an AWS CodeBuild project that acts as a self-hosted runner for GitHub Actions jobs, plus the IAM service role and CloudWatch log group it needs.

## Important: Dual Environment Setup

This Terraform creates **NEW resources** with a `-terraform` suffix. The existing `alfac-github-ci-runner` project remains untouched.
#
**Two Environments:**
1. **Existing** (`alfac-github-ci-runner`) - Manually created in the console
2. **Terraform** (`alfac-github-ci-runner-terraform`) - IaC-managed, new resources

**See:** [DUAL_ENVIRONMENT.md](DUAL_ENVIRONMENT.md) for details on switching between them.

**terraform destroy** only removes Terraform resources, NOT the existing project.

## Architecture

```
GitHub Actions job (runs-on: codebuild-<project>-<run_id>-<run_attempt>)
        ↓
GitHub webhook (WORKFLOW_JOB_QUEUED) → CodeBuild webhook
        ↓
CodeBuild project (matches project name in the label)
        ↓
Build container (amazonlinux-x86_64-standard:6.0) runs the job
        ↓
Logs → CloudWatch Logs (/aws/codebuild/<project>)
```

## Resources Created (with -terraform suffix)

| Resource Type | Name |
|---------------|------|
| **CodeBuild Project** | `alfac-github-ci-runner-terraform` |
| **IAM Service Role** | `codebuild-alfac-github-ci-runner-terraform-service-role` (path `/service-role/`) |
| **IAM Inline Policy** | `CodeBuildBasePolicy-alfac-github-ci-runner-terraform-us-east-1` |
| **CloudWatch Log Group** | `/aws/codebuild/alfac-github-ci-runner-terraform` |
| **GitHub Webhook** | Created on `alfac-nelson/github_codebuilder` |

**The existing resources are NOT managed by Terraform and remain untouched.**

## Prerequisites

1. **AWS CLI** configured with the `aflac` profile
2. **Terraform** >= 1.5.0 installed
3. **GitHub OAuth source credential** already configured in the account (`aws codebuild list-source-credentials --profile aflac --region us-east-1` should show `GITHUB` / `OAUTH`)
4. Permission to create CodeBuild projects, IAM roles and policies, and CloudWatch log groups

## Files

| File | Purpose |
|------|---------|
| `versions.tf` | Terraform and AWS provider versions, provider configuration |
| `variables.tf` | Input variables and defaults |
| `iam.tf` | Service role, trust policy, and inline policy |
| `main.tf` | Log group, CodeBuild project, and GitHub webhook |
| `outputs.tf` | Project ARN, role ARN, webhook payload URL |

## Quick Start

### 1. Navigate

```bash
cd C:\my\github_codebuilder\terraform
```

### 2. Review Variables

Defaults match the existing project. Override in a `terraform.tfvars` file if needed:

- `project_name` - defaults to `alfac-github-ci-runner-terraform`
- `github_repo_url` - defaults to `https://github.com/alfac-nelson/github_codebuilder.git`
- `compute_type` - defaults to `BUILD_GENERAL1_MEDIUM`
- `image` - defaults to `aws/codebuild/amazonlinux-x86_64-standard:6.0`
- `build_timeout_minutes` / `queued_timeout_minutes` - default to 60 / 480

### 3. Initialize Terraform

```bash
terraform init
```

### 4. Review Plan

```bash
terraform plan
```

### 5. Deploy Infrastructure

```bash
terraform apply
```

Type `yes` when prompted.

### 6. Post-Deployment Steps

#### a. Verify the project

```bash
aws codebuild batch-get-projects --names alfac-github-ci-runner-terraform --profile aflac --region us-east-1
```

Check that the webhook status is `ACTIVE`.

#### b. Use the project from a workflow

Set the job's `runs-on` label to match the project name:

```yaml
runs-on:
  - codebuild-alfac-github-ci-runner-terraform-${{ github.run_id }}-${{ github.run_attempt }}
```

Do not run a workflow against this label before `terraform apply` has finished, or the job will wait until the queued timeout.

## Verification

```bash
terraform output codebuild_project_arn
terraform output webhook_payload_url
```

## Troubleshooting

### Job stays queued

1. Confirm the project exists: `aws codebuild list-projects --profile aflac --region us-east-1`
2. Confirm the `runs-on` label uses the exact project name
3. Confirm the webhook is `ACTIVE` in the project's GitHub settings

### Webhook creation fails

- The GitHub OAuth source credential must have access to the repository. Re-authorize it in the CodeBuild console if needed.

### Permission errors on apply

- The `aflac` profile needs CodeBuild, IAM, and CloudWatch Logs permissions.

## Cleanup

To destroy Terraform-managed resources:

```bash
terraform destroy
```

**What gets deleted (Terraform resources only):**
- CodeBuild project `alfac-github-ci-runner-terraform`
- IAM role and inline policy for the `-terraform` service role
- CloudWatch log group `/aws/codebuild/alfac-github-ci-runner-terraform`
- GitHub webhook created by the project

**What remains untouched (existing resources):**
- CodeBuild project `alfac-github-ci-runner`
- Its service role and webhook

## Notes

- Both projects point at the same repository. A job labeled for one project is picked up only by that project, but both webhooks receive every queued event.
- The Terraform state is local (no backend is configured). Keep `terraform.tfstate` safe or add a remote backend before sharing this configuration.
- The OAuth source credential is account-wide and shared with the existing project.

## Support

1. Check CodeBuild build logs in CloudWatch: `/aws/codebuild/alfac-github-ci-runner-terraform`
2. Check the project's build history in the CodeBuild console
3. Verify IAM permissions on the service role

## License

Internal use only.
