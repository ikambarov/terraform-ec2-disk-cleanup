variable "aws_region" {
  description = "AWS region for all resources."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name prefix used for resources."
  type        = string
  default     = "ec2-disk-cleanup"
}

variable "tags" {
  description = "Additional tags applied to supported resources."
  type        = map(string)
  default     = {}
}

variable "instance_type" {
  description = "EC2 instance type for the cleanup target."
  type        = string
  default     = "t3.micro"
}

variable "ami_id" {
  description = "Optional AMI id. When null, Terraform looks up the latest standard Amazon Linux 2023 x86_64 AMI."
  type        = string
  default     = null
}

variable "key_name" {
  description = "Optional EC2 key pair name for SSH access."
  type        = string
  default     = null
}

variable "allowed_ssh_cidr_blocks" {
  description = "CIDR blocks allowed to SSH to the instance. Leave empty to allow no inbound SSH."
  type        = list(string)
  default     = []
}

variable "root_volume_size_gb" {
  description = "Root EBS volume size in GiB."
  type        = number
  default     = 20

  validation {
    condition     = var.root_volume_size_gb >= 8
    error_message = "root_volume_size_gb must be at least 8."
  }
}

variable "root_volume_encrypted" {
  description = "Whether to encrypt the root EBS volume."
  type        = bool
  default     = true
}

variable "metrics_collection_interval" {
  description = "CloudWatch Agent disk metric collection interval in seconds."
  type        = number
  default     = 60

  validation {
    condition     = var.metrics_collection_interval >= 60
    error_message = "metrics_collection_interval must be 60 or greater to avoid high-resolution custom metric cost surprises."
  }
}

variable "disk_threshold_percent" {
  description = "Disk usage threshold that triggers cleanup."
  type        = number
  default     = 85

  validation {
    condition     = var.disk_threshold_percent > 0 && var.disk_threshold_percent < 100
    error_message = "disk_threshold_percent must be greater than 0 and less than 100."
  }
}

variable "alarm_evaluation_periods" {
  description = "Number of metric periods above threshold before the alarm enters ALARM."
  type        = number
  default     = 1
}

variable "alarm_period_seconds" {
  description = "CloudWatch alarm period in seconds."
  type        = number
  default     = 60
}

variable "lambda_zip_path" {
  description = "Path to the packaged Lambda zip. Relative paths resolve from this Terraform module."
  type        = string
  default     = "dist/ec2-disk-cleanup-lambda.zip"
}

variable "lambda_runtime" {
  description = "Lambda Python runtime."
  type        = string
  default     = "python3.14"
}

variable "lambda_timeout_seconds" {
  description = "Lambda timeout. Must exceed the SSM wait time."
  type        = number
  default     = 660

  validation {
    condition     = var.lambda_timeout_seconds >= 60 && var.lambda_timeout_seconds <= 900
    error_message = "lambda_timeout_seconds must be between 60 and 900."
  }
}

variable "lambda_memory_mb" {
  description = "Lambda memory size in MB."
  type        = number
  default     = 256
}

variable "required_tag_key" {
  description = "Instance tag key required by the Lambda before cleanup."
  type        = string
  default     = "AutoDiskCleanup"
}

variable "required_tag_value" {
  description = "Instance tag value required by the Lambda before cleanup."
  type        = string
  default     = "enabled"
}

variable "lambda_tmp_file_retention_days" {
  description = "Retain /tmp files for this many days before Lambda cleanup considers them eligible."
  type        = number
  default     = 1
}

variable "lambda_log_file_retention_days" {
  description = "Retain rotated /var/log files for this many days before Lambda cleanup considers them eligible."
  type        = number
  default     = 7
}

variable "cloudwatch_log_retention_days" {
  description = "Retention in days for the Lambda CloudWatch log group. Set to 0 to never expire logs."
  type        = number
  default     = 7
}

variable "ssm_document_name" {
  description = "SSM document used by Lambda Run Command."
  type        = string
  default     = "AWS-RunShellScript"
}

variable "ssm_poll_seconds" {
  description = "Seconds between Lambda SSM command status polls."
  type        = number
  default     = 3
}

variable "ssm_wait_seconds" {
  description = "Maximum seconds Lambda waits for the SSM command invocation."
  type        = number
  default     = 600
}

variable "ssm_timeout_seconds" {
  description = "SSM command timeout in seconds."
  type        = number
  default     = 600
}

variable "sns_email_endpoints" {
  description = "Email addresses to subscribe to the notification topic."
  type        = list(string)
  default     = []
}

variable "sns_https_endpoints" {
  description = "HTTPS endpoints to subscribe to the notification topic, such as a webhook bridge."
  type        = list(string)
  default     = []
}
