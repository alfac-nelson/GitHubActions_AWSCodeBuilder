# Deployment Checklist - GitHub CI Runner (CodeBuild)

## Pre-Deployment

- [ ] AWS CLI installed and configured with `aflac` profile
- [ ] Terraform >= 1.5.0 installed
- [ ] GitHub OAuth source credential present in the account (`aws codebuild list-source-credentials --profile aflac --region us-east-1`)
- [ ] Repository `alfac-nelson/github_codebuilder` accessible to the OAuth credential

## Deployment Steps

### 1. Review Variables
- [ ] Confirm `project_name` (default `alfac-github-ci-runner-terraform`)
- [ ] Confirm `github_repo_url`
- [ ] Review `compute_type`, `image`, and timeouts in `variables.tf`

### 2. Initialize and Deploy
- [ ] Run `terraform init`
- [ ] Run `terraform plan` (review changes)
- [ ] Run `terraform apply`
- [ ] Confirm with `yes`

### 3. Post-Deployment Verification
- [ ] Project exists: `aws codebuild batch-get-projects --names alfac-github-ci-runner-terraform --profile aflac --region us-east-1`
- [ ] Webhook status is `ACTIVE` in the output
- [ ] Log group exists: `/aws/codebuild/alfac-github-ci-runner-terraform`
- [ ] Outputs available: `terraform output`

### 4. Workflow Configuration
- [ ] Update `runs-on` in the workflow to `codebuild-alfac-github-ci-runner-terraform-${{ github.run_id }}-${{ github.run_attempt }}`
- [ ] Trigger a workflow run and confirm it leaves the queued state

## Troubleshooting

### Job stays queued
- Check the `runs-on` label matches the project name exactly
- Check the project exists in us-east-1
- Check the webhook is `ACTIVE`

### Webhook not created
- Check the OAuth credential can access `alfac-nelson/github_codebuilder`
- Re-run `terraform apply` after fixing access

### Build fails
- Check CloudWatch Logs: `/aws/codebuild/alfac-github-ci-runner-terraform`

## Maintenance

### Update Configuration
1. Edit the relevant `.tf` file or `terraform.tfvars`
2. Run `terraform plan` and `terraform apply`

### Rotate Source Credentials
- Re-authorize the GitHub OAuth credential in the CodeBuild console. No Terraform change is needed unless the credential ARN changes.

## Cleanup (if needed)

```bash
terraform destroy
```

Warning: this deletes the `-terraform` project, its service role, its log group, and its webhook. The existing `alfac-github-ci-runner` project is not affected.

## Support Contacts

- AWS Account: 834829128384
- Region: us-east-1
- Profile: aflac

## Notes

- Build timeout: 60 minutes
- Queued timeout: 480 minutes
- Compute: BUILD_GENERAL1_MEDIUM on Amazon Linux 2023 standard image
