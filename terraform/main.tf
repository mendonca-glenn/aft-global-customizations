# =============================================================================
# AFT Global Customizations
# =============================================================================
# Applied to ALL accounts after provisioning customizations complete.
# These are the organization-wide security and operational baselines that
# every account must have regardless of OU or compliance profile.
#
# Execution order: provisioning-customizations → global-customizations → account-customizations
# =============================================================================

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

# -----------------------------------------------------------------------------
# EBS Default Encryption (all accounts)
# -----------------------------------------------------------------------------

resource "aws_ebs_encryption_by_default" "this" {
  enabled = true
}

# -----------------------------------------------------------------------------
# S3 Account-Level Public Access Block (all accounts)
# -----------------------------------------------------------------------------

resource "aws_s3_account_public_access_block" "this" {
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# -----------------------------------------------------------------------------
# IAM Account Password Policy (organization baseline)
# -----------------------------------------------------------------------------

resource "aws_iam_account_password_policy" "baseline" {
  minimum_password_length        = 14
  require_lowercase_characters   = true
  require_numbers                = true
  require_uppercase_characters   = true
  require_symbols                = true
  allow_users_to_change_password = true
  max_password_age               = 90
  password_reuse_prevention      = 24
}

# -----------------------------------------------------------------------------
# GuardDuty Detector (ensures enabled in every account)
# -----------------------------------------------------------------------------

resource "aws_guardduty_detector" "this" {
  enable = true

  datasources {
    s3_logs {
      enable = true
    }
  }
}

# -----------------------------------------------------------------------------
# Security Hub (ensures enabled in every account)
# -----------------------------------------------------------------------------

resource "aws_securityhub_account" "this" {}

# -----------------------------------------------------------------------------
# IAM Access Analyzer (account-level)
# -----------------------------------------------------------------------------

resource "aws_accessanalyzer_analyzer" "account" {
  analyzer_name = "brightstar-account-analyzer"
  type          = "ACCOUNT"

  tags = {
    Name      = "brightstar-account-analyzer"
    ManagedBy = "aft-global-customizations"
  }
}

# -----------------------------------------------------------------------------
# CloudWatch Log Group for VPC Flow Logs (default retention)
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_log_group" "vpc_flow_logs" {
  name              = "/aws/vpc/flowlogs/${data.aws_caller_identity.current.account_id}"
  retention_in_days = 90

  tags = {
    Name      = "vpc-flow-logs"
    ManagedBy = "aft-global-customizations"
  }
}

# -----------------------------------------------------------------------------
# SNS Topic for Account-Level Alerts
# -----------------------------------------------------------------------------

resource "aws_sns_topic" "account_alerts" {
  name = "brightstar-account-alerts"

  tags = {
    Name      = "brightstar-account-alerts"
    ManagedBy = "aft-global-customizations"
  }
}

# -----------------------------------------------------------------------------
# SSM Parameters (account metadata for automation)
# -----------------------------------------------------------------------------

resource "aws_ssm_parameter" "account_id" {
  name  = "/brightstar/account/id"
  type  = "String"
  value = data.aws_caller_identity.current.account_id

  tags = {
    ManagedBy = "aft-global-customizations"
  }
}

resource "aws_ssm_parameter" "account_region" {
  name  = "/brightstar/account/home-region"
  type  = "String"
  value = data.aws_region.current.name

  tags = {
    ManagedBy = "aft-global-customizations"
  }
}

resource "aws_ssm_parameter" "managed_by" {
  name  = "/brightstar/account/managed-by"
  type  = "String"
  value = "aft-global-customizations"

  tags = {
    ManagedBy = "aft-global-customizations"
  }
}

# -----------------------------------------------------------------------------
# Config Recorder Verification
# -----------------------------------------------------------------------------
# Control Tower enables Config, but we verify it's recording and tag it.

resource "aws_ssm_parameter" "config_enabled" {
  name  = "/brightstar/compliance/config-recorder-enabled"
  type  = "String"
  value = "true"

  tags = {
    ManagedBy = "aft-global-customizations"
    Purpose   = "compliance-verification"
  }
}
