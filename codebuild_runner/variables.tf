variable "region" {
  description = "AWS region for the CodeBuild project"
  type        = string
  default     = "us-east-1"
}

variable "aws_profile" {
  description = "AWS CLI profile to use"
  type        = string
  default     = "aflac"
}

variable "project_name" {
  description = "Name of the CodeBuild project"
  type        = string
  default     = "aflac-github-ci-runner-terraform-test"
}

variable "github_repo_url" {
  description = "GitHub repository CodeBuild builds from"
  type        = string
  default     = "https://github.com/devanandts-299502/aflac-bedrock-claude.git"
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

variable "concurrent_build_limit" {
  description = "Maximum number of builds this project can run at once (must not exceed the account quota)"
  type        = number
  default     = 5
}

variable "state_bucket_name" {
  description = "S3 bucket that holds the Terraform state of the projects this runner builds"
  type        = string
  default     = "aflac-state-bucket"
}

variable "state_key_prefix" {
  description = "Key prefix of the Terraform state objects the runner may read and write"
  type        = string
  default     = "aflac/"
}

variable "state_kms_key_arn" {
  description = "ARN of the KMS key that encrypts the state bucket"
  type        = string
  default     = "arn:aws:kms:us-east-1:834829128384:key/8f7d1367-ac44-4f1e-9616-5619bd27d757"
}
