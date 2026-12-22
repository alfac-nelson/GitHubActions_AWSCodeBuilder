# Copy this file to terraform.tfvars and fill in your own values.
# Do not commit terraform.tfvars.

aws_region         = "us-east-1"
aws_profile        = "aflac"
state_bucket_name  = "aflac-state-bucket"
state_key_prefix   = "aflac/"
kms_alias          = "alias/aflac-terraform-state"
expected_org_id    = null                 # or "o-xxxxxxxxxx"
log_retention_days = 90
prevent_destroy    = false

tags = {
  Owner       = "aflac"
  Environment = "test"
  ManagedBy   = "Terraform"
}
