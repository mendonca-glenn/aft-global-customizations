# AFT Global Customizations

Applied to **every account** in the organization after provisioning customizations complete. These are non-negotiable security and operational baselines.

## What This Configures

| Resource | Purpose |
|----------|---------|
| EBS Default Encryption | All EBS volumes encrypted by default |
| S3 Public Access Block | Account-level block on all public S3 access |
| IAM Password Policy | 14 char minimum, 90-day rotation, 24 history |
| GuardDuty Detector | Threat detection enabled with S3 protection |
| Security Hub | Centralized findings enabled |
| IAM Access Analyzer | Account-level analyzer for overly permissive policies |
| VPC Flow Logs Log Group | Pre-created log group for VPC flow logs |
| SNS Alerts Topic | Account-level alert routing |
| SSM Parameters | Account metadata for automation (account ID, region, managed-by) |
| Config Verification | SSM parameter confirming Config recorder is active |

## Execution Order

```
1. Control Tower creates account + deploys baselines
2. AFT runs aft-account-provisioning-customizations
3. AFT runs aft-global-customizations (THIS REPO)
4. AFT runs aft-account-customizations (profile-specific)
```

## Difference from Account Customizations

- **Global** = same for every account, no exceptions
- **Account** = varies by compliance profile (NA, EU, Canada, etc.)

## Files

```
terraform/
├── main.tf        # All global customization resources
└── variables.tf   # No variables needed (uses data sources)
```
