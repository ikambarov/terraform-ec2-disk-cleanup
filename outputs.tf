output "instance_id" {
  description = "EC2 instance id monitored by the alarm."
  value       = aws_instance.cleanup_target.id
}

output "instance_public_ip" {
  description = "Public IP of the EC2 instance."
  value       = aws_instance.cleanup_target.public_ip
}

output "default_vpc_id" {
  description = "Default VPC used by the EC2 instance."
  value       = data.aws_vpc.default.id
}

output "default_subnet_id" {
  description = "Default subnet selected for the EC2 instance."
  value       = local.default_subnet_id
}

output "default_subnet_ids" {
  description = "Three default subnet ids considered for placement."
  value       = local.default_subnet_ids
}

output "selected_default_subnet_azs" {
  description = "Three availability zones used to discover default subnets."
  value       = local.selected_default_subnet_azs
}

output "cloudwatch_alarm_name" {
  description = "CloudWatch alarm that triggers cleanup."
  value       = aws_cloudwatch_metric_alarm.root_disk_used_percent.alarm_name
}

output "lambda_function_name" {
  description = "Cleanup Lambda function name."
  value       = aws_lambda_function.cleanup.function_name
}

output "sns_topic_arn" {
  description = "SNS topic used for cleanup notifications."
  value       = aws_sns_topic.notifications.arn
}

output "lambda_zip_path" {
  description = "Lambda zip path Terraform uploads."
  value       = local.lambda_zip_file
}

output "manual_lambda_test_event" {
  description = "Manual Lambda test event for this instance."
  value = jsonencode({
    instance_id = aws_instance.cleanup_target.id
    mount_path  = "/"
  })
}

output "ssm_fill_tmp_test_command" {
  description = "Example SSM command to create a temporary disk pressure file under /tmp."
  value       = "aws ssm send-command --instance-ids ${aws_instance.cleanup_target.id} --document-name AWS-RunShellScript --parameters commands='[\"sudo fallocate -l 7G /tmp/disk-cleanup-test-file\"]'"
}
