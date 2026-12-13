variable "region" {
  description = "AWS region for the CodeBuild project"
  type        = string
  default     = "us-east-1"
}

# variable "aws_profile" {
#   description = "AWS CLI profile to use"
#   type        = string
#   default     = "alfac"
# }

variable "project_name" {
  description = "Name of the CodeBuild project"
  type        = string
  default     = "aflac-github-ci-runner-terraform-test"
}

variable "github_repo_url" {
  description = "GitHub repository CodeBuild builds from"
  type        = string
  default     = "https://github.com/devanandts-299502/aflac-codebuild-test.git"
}

variable "github_connection_name" {
  description = "Name of the CodeConnections GitHub connection"
  type        = string
  default     = "aflac-github-connection"
}
variable "build_timeout_minutes" {
  description = "Build timeout in minutes"
  type        = number
  default     = 60
}

variable "queued_timeout_minutes" {
  description = "Queued timeout in minutes"
  type        = number
  default     = 15
}

variable "compute_type" {
  description = "CodeBuild compute type"
  type        = string
  default     = "BUILD_GENERAL1_MEDIUM"
}

variable "image" {
  description = "CodeBuild container image"
  type        = string
  default     = "aws/codebuild/amazonlinux-x86_64-standard:6.0"
}
