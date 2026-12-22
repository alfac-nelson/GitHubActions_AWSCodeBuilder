# Lookups used by the other files
data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}

locals {
  org_id      = var.expected_org_id
  partition   = data.aws_partition.current.partition
  account_id  = data.aws_caller_identity.current.account_id
  bucket_arn  = "arn:${local.partition}:s3:::${var.state_bucket_name}"
  objects_arn = "${local.bucket_arn}/${var.state_key_prefix}*"
}
