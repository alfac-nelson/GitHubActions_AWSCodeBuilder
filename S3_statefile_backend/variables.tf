variable "aws_region" {
  description = "Region where the state bucket and KMS key are created"
  type        = string
}

variable "aws_profile" {
  description = "AWS CLI profile to use. Set to null to use default credentials."
  type        = string
  default     = null
}

variable "state_bucket_name" {
  description = "Globally unique S3 bucket name for Terraform state"
  type        = string
}

variable "state_key_prefix" {
  description = "Key prefix that Terraform state files are stored under, e.g. \"my-project/\". Must end with /"
  type        = string

  validation {
    condition     = can(regex("/$", var.state_key_prefix))
    error_message = "state_key_prefix must end with a slash, e.g. \"my-project/\"."
  }
}

variable "kms_alias" {
  description = "Alias for the KMS key that encrypts the state bucket, e.g. \"alias/terraform-state\""
  type        = string
  default     = "alias/terraform-state"
}

variable "tags" {
  description = "Tags applied to every resource"
  type        = map(string)
  default     = {}
}

variable "expected_org_id" {
  description = "AWS Organization ID the account must belong to, e.g. o-xxxxxxxxxx. Leave null to skip the check."
  type        = string
  default     = null
}

variable "log_retention_days" {
  description = "Days to keep old (noncurrent) state versions"
  type        = number
  default     = 90
}

variable "prevent_destroy" {
  description = "Protect the bucket and KMS key from accidental destroy. Set false only for a throwaway test environment."
  type        = bool
  default     = true
}
