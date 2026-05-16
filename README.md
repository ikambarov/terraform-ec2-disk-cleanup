# Terraform EC2 Disk Cleanup Demo

This Terraform stack creates a small EC2 target instance in the account’s default VPC, installs and starts the SSM Agent and CloudWatch Agent, creates CloudWatch alarms for root disk usage, and sets up EventBridge to invoke disk cleanup Lambda function that cleans up disk space and sends notifications through SNS.

![architecture](attachments/image.png)

## Lambda Package

This repo includes the packaged Lambda at:

```text
dist/ec2-disk-cleanup-lambda.zip
```

The EC2 instance is tagged `AutoDiskCleanup=enabled`, which the Lambda requires before it sends an SSM command.

## Deploy

Optional `terraform.tfvars` example:

```hcl
aws_region   = "us-east-1"
project_name = "ec2-disk-cleanup"

# Email recipients must confirm the SNS subscription email.
sns_email_endpoints = ["you@example.com"]

# Raw Slack incoming webhooks generally need a bridge that can handle SNS
# confirmation and message format.
sns_https_endpoints = ["https://example.com/sns-webhook"]

# Optional SSH access.
key_name                = "my-key"
allowed_ssh_cidr_blocks = ["203.0.113.10/32"]
```
