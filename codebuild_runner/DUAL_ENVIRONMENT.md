# Dual Environment Setup - Existing vs Terraform

This Terraform configuration creates **NEW resources** with a `-terraform` suffix. The existing CodeBuild project remains untouched for troubleshooting.

## Two Separate Environments

### Environment 1: Existing (Manual)
**For troubleshooting and comparison**

| Resource | Name |
|----------|------|
| CodeBuild Project | `alfac-github-ci-runner` |
| Service Role | `codebuild-alfac-github-ci-runner-service-role` |
| Log Group | `/aws/codebuild/alfac-github-ci-runner` |
| Webhook | Created manually on `alfac-nelson/github_codebuilder` |
| **Status** | Already exists, managed manually |

### Environment 2: Terraform (IaC)
**Managed by Terraform**

| Resource | Name |
|----------|------|
| CodeBuild Project | `alfac-github-ci-runner-terraform` |
| Service Role | `codebuild-alfac-github-ci-runner-terraform-service-role` |
| Log Group | `/aws/codebuild/alfac-github-ci-runner-terraform` |
| Webhook | Created by Terraform on `alfac-nelson/github_codebuilder` |
| **Status** | Created by Terraform |

---

## Why Two Environments?

1. **Safety**: `terraform destroy` only removes Terraform-managed resources
2. **Troubleshooting**: Keep the existing project for comparison
3. **Testing**: Test changes without affecting the manual setup

---

## Choosing an Environment

Each workflow job selects a project through its `runs-on` label:

- Existing: `codebuild-alfac-github-ci-runner-${{ github.run_id }}-${{ github.run_attempt }}`
- Terraform: `codebuild-alfac-github-ci-runner-terraform-${{ github.run_id }}-${{ github.run_attempt }}`

CodeBuild starts a build only in the project whose name matches the label, so the two environments do not pick up each other's jobs.

**Caution:** both projects point at the same repository, so both webhooks receive every `WORKFLOW_JOB_QUEUED` event. Only the matching project runs the job. If you want full isolation, point the Terraform project at a different repository.

---

## Authentication

Both projects use the account-wide GitHub OAuth source credential (`token/github`). Terraform does not create or manage this credential. Revoking it affects both environments.

---

## Switching Workflow

### From Existing to Terraform
1. `terraform apply` (create the Terraform project)
2. Change the `runs-on` label in the workflow to the `-terraform` name
3. Trigger a workflow run and confirm it leaves the queued state

### From Terraform to Existing
1. Change the `runs-on` label back to `codebuild-alfac-github-ci-runner-...`
2. Trigger a workflow run

---

## Comparing Both Environments

```bash
aws codebuild batch-get-projects --names alfac-github-ci-runner alfac-github-ci-runner-terraform --profile aflac --region us-east-1
```

## Cleanup

`terraform destroy` removes only the `-terraform` project, its role, its log group, and its webhook. The existing project is not changed.
