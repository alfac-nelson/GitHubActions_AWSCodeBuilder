output "codebuild_project_arn" {
  description = "ARN of the CodeBuild project"
  value       = aws_codebuild_project.github_ci_runner.arn
}

output "codebuild_service_role_arn" {
  description = "ARN of the CodeBuild service role"
  value       = aws_iam_role.codebuild.arn
}

output "webhook_payload_url" {
  description = "Payload URL CodeBuild registered with GitHub"
  value       = aws_codebuild_webhook.github_ci_runner.payload_url
}

##