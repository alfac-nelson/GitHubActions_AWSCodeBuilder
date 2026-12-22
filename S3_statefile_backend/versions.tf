terraform {
  required_version = ">= 1.11.0" # S3-native locking (use_lockfile) is GA from 1.11

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region  = var.aws_region
  profile = var.aws_profile # set to null to use default credentials or environment variables

  default_tags {
    tags = var.tags
  }
}
