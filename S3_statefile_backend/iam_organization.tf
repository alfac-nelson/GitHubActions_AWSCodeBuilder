# ---------------- Organization (disabled for single-account test) ----------------
# Uncomment both blocks when the state must be shared across an AWS Organization.

# data "aws_organizations_organization" "this" {
#   count = var.expected_org_id == null ? 0 : 1
# }

# check "org_membership" {
#   assert {
#     condition     = var.expected_org_id == null || one(data.aws_organizations_organization.this[*].id) == var.expected_org_id
#     error_message = "This account is not in organization ${var.expected_org_id}."
#   }
# }

# ---------------- Access policies (attach to roles yourself) ----------------

# Apply role: read/write state and manage the .tflock object
data "aws_iam_policy_document" "state_apply" {
  statement {
    sid       = "ListStatePrefix"
    actions   = ["s3:ListBucket"]
    resources = [local.bucket_arn]

    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values   = ["${var.state_key_prefix}*"]
    }
  }

  statement {
    sid       = "ReadWriteState"
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = [local.objects_arn]
  }

  statement {
    sid       = "UseStateKey"
    actions   = ["kms:Encrypt", "kms:Decrypt", "kms:GenerateDataKey", "kms:DescribeKey"]
    resources = [aws_kms_key.state.arn]
  }
}

# Reviewers: read-only
data "aws_iam_policy_document" "state_reviewer" {
  statement {
    sid       = "ListStatePrefix"
    actions   = ["s3:ListBucket"]
    resources = [local.bucket_arn]

    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values   = ["${var.state_key_prefix}*"]
    }
  }

  statement {
    sid       = "ReadState"
    actions   = ["s3:GetObject"]
    resources = [local.objects_arn]
  }

  statement {
    sid       = "DecryptState"
    actions   = ["kms:Decrypt", "kms:DescribeKey"]
    resources = [aws_kms_key.state.arn]
  }
}
