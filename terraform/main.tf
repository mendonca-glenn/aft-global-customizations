# =============================================================================
# AFT Global Customizations
# =============================================================================
# Applied to ALL accounts provisioned via AFT.
# Implements baseline security services, KMS CMKs, permission boundaries,
# and CloudWatch OAM links.
# =============================================================================

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

# -----------------------------------------------------------------------------
# KMS Customer-Managed Keys (per-account)
# -----------------------------------------------------------------------------

module "kms_keys" {
  source = "../../modules/kms-key"

  account_id = data.aws_caller_identity.current.account_id
  key_types  = ["s3", "rds", "ebs", "backup", "secrets"]
}

# -----------------------------------------------------------------------------
# IAM Permission Boundary
# -----------------------------------------------------------------------------

resource "aws_iam_policy" "permission_boundary" {
  name        = "BrightstarPermissionBoundary"
  description = "Permission boundary applied to all IAM roles in workload accounts"
  policy      = file("${path.module}/policies/permission-boundary.json")
}

# -----------------------------------------------------------------------------
# CloudWatch OAM Link (cross-account observability)
# -----------------------------------------------------------------------------

resource "aws_oam_link" "operations" {
  label_template  = "$AccountName"
  resource_types  = ["AWS::CloudWatch::Metric", "AWS::Logs::LogGroup", "AWS::XRay::Trace"]
  sink_identifier = var.oam_sink_arn
}

# -----------------------------------------------------------------------------
# EBS Default Encryption
# -----------------------------------------------------------------------------

resource "aws_ebs_encryption_by_default" "this" {
  enabled = true
}

resource "aws_ebs_default_kms_key" "this" {
  key_arn = module.kms_keys.key_arns["ebs"]
}

# -----------------------------------------------------------------------------
# S3 Account-Level Public Access Block
# -----------------------------------------------------------------------------

resource "aws_s3_account_public_access_block" "this" {
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
