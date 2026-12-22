# Quick Reference - Terraform vs Existing CodeBuild Project

## Resource Names

| Resource | Existing (Manual) | Terraform (IaC) |
|----------|-------------------|-----------------|
| CodeBuild Project | `alfac-github-ci-runner` | `alfac-github-ci-runner-terraform` |
| Service Role | `codebuild-alfac-github-ci-runner-service-role` | `codebuild-alfac-github-ci-runner-terraform-service-role` |
| Log Group | `/aws/codebuild/alfac-github-ci-runner` | `/aws/codebuild/alfac-github-ci-runner-terraform` |

## AWS Profile

```ini
# ~/.aws/credentials
[aflac]
aws_access_key_id = ... (existing)
aws_secret_access_key = ... (existing)
```

Always pass the region, since the profile has no default:

```bash
--profile aflac --region us-east-1
```

## Common Commands

### List Projects
```bash
aws codebuild list-projects --profile aflac --region us-east-1
```

### Describe Existing Project
```bash
aws codebuild batch-get-projects --names alfac-github-ci-runner --profile aflac --region us-east-1
```

### Describe Terraform Project
```bash
aws codebuild batch-get-projects --names alfac-github-ci-runner-terraform --profile aflac --region us-east-1
```

### Check Source Credentials
```bash
aws codebuild list-source-credentials --profile aflac --region us-east-1
```

### View Logs (Existing)
```bash
aws logs tail /aws/codebuild/alfac-github-ci-runner --follow --profile aflac --region us-east-1
```

### View Logs (Terraform)
```bash
aws logs tail /aws/codebuild/alfac-github-ci-runner-terraform --follow --profile aflac --region us-east-1
```

### List Project Builds (Terraform)
```bash
aws codebuild list-builds-for-project --project-name alfac-github-ci-runner-terraform --profile aflac --region us-east-1
```

## Terraform Commands

```bash
terraform init
terraform plan
terraform apply
terraform output
terraform show
terraform destroy   # removes only the -terraform resources
```

## Workflow Label

```yaml
runs-on:
  - codebuild-alfac-github-ci-runner-terraform-${{ github.run_id }}-${{ github.run_attempt }}
```

## Troubleshooting

- Job queued forever: check the label matches the project name exactly and the project exists in us-east-1.
- Expired credentials: the `aflac` profile must have valid keys (`aws sts get-caller-identity --profile aflac`).
- Webhook missing: check `batch-get-projects` output under `webhook`.

## Summary

- Existing = `alfac-github-ci-runner` (manual)
- Terraform = `alfac-github-ci-runner-terraform` (IaC)
- `terraform destroy` removes only Terraform resources
