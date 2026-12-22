terraform {
  required_version = ">= 1.11.0, < 2.0.0"

  # Uncomment after the state bucket and KMS key from the bootstrap runbook exist.
  backend "s3" {
    bucket       = "aflac-state-bucket"
    key          = "aflac/codebuild/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    profile      = "aflac"
    kms_key_id   = "arn:aws:kms:us-east-1:834829128384:key/8f7d1367-ac44-4f1e-9616-5619bd27d757"
    use_lockfile = true
  }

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
