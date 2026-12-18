terraform {
  required_version = ">= 1.11.0, < 2.0.0"

  # Uncomment after the state bucket and KMS key from the bootstrap runbook exist.
  # backend "s3" {
  #   bucket       = "<state-bucket>"
  #   key          = "bedrock-claude/terraform.tfstate"
  #   region       = "ap-northeast-1"
  #   encrypt      = true
  #   kms_key_id   = "<state-kms-key-arn>"
  #   use_lockfile = true
  # }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.region
  profile = var.aws_profile
}
