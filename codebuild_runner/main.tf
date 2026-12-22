resource "aws_cloudwatch_log_group" "codebuild" {
  name = "/aws/codebuild/${var.project_name}"
}

resource "aws_codeconnections_connection" "github" {
  name          = var.github_connection_name
  provider_type = "GitHub"
}

resource "terraform_data" "wait_for_github_connection" {
  triggers_replace = aws_codeconnections_connection.github.arn

  provisioner "local-exec" {
    interpreter = ["PowerShell", "-NoProfile", "-Command"]
    command     = "$arn = '${aws_codeconnections_connection.github.arn}'; $deadline = (Get-Date).AddMinutes(20); do { $status = aws codeconnections get-connection --connection-arn $arn --region ${var.region} --profile ${var.aws_profile} --query 'Connection.ConnectionStatus' --output text; if ($status -eq 'AVAILABLE') { exit 0 }; Write-Host ('Connection status: ' + $status + '. Approve it in the CodeBuild console (Developer Tools > Settings > Connections > ${var.github_connection_name} > Update pending connection).'); Start-Sleep -Seconds 20 } while ((Get-Date) -lt $deadline); Write-Error 'Connection was not approved within 20 minutes. Approve it and run terraform apply again.'; exit 1"
  }
}

resource "aws_codebuild_project" "github_ci_runner" {
  name           = var.project_name
  service_role   = aws_iam_role.codebuild.arn
  build_timeout  = var.build_timeout_minutes
  queued_timeout = var.queued_timeout_minutes

  concurrent_build_limit = var.concurrent_build_limit

  source {
    type            = "GITHUB"
    location        = var.github_repo_url
    git_clone_depth = 1
    buildspec       = <<-EOT
      version: 0.2
      phases:
        build:
          commands:
            - echo "GitHub Actions runner project"
    EOT

    auth {
      type     = "CODECONNECTIONS"
      resource = aws_codeconnections_connection.github.arn
    }
  }

  artifacts {
    type = "NO_ARTIFACTS"
  }

  cache {
    type = "NO_CACHE"
  }

  environment {
    compute_type                = var.compute_type
    image                       = var.image
    type                        = "LINUX_CONTAINER"
    image_pull_credentials_type = "CODEBUILD"
    privileged_mode             = true
  }

  logs_config {
    cloudwatch_logs {
      status     = "ENABLED"
      group_name = aws_cloudwatch_log_group.codebuild.name
    }

    s3_logs {
      status = "DISABLED"
    }
  }

  depends_on = [
    aws_iam_role_policy.codebuild_base,
    terraform_data.wait_for_github_connection,
  ]
}

resource "aws_codebuild_webhook" "github_ci_runner" {
  project_name = aws_codebuild_project.github_ci_runner.name
  build_type   = "BUILD"

  filter_group {
    filter {
      type    = "EVENT"
      pattern = "WORKFLOW_JOB_QUEUED"
    }
  }
}
