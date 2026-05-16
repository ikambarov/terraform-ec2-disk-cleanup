resource "aws_cloudwatch_log_group" "lambda" {
  name              = local.lambda_log_group
  retention_in_days = var.cloudwatch_log_retention_days
  tags              = local.common_tags
}

resource "aws_lambda_function" "cleanup" {
  function_name = local.lambda_function_name
  role          = aws_iam_role.lambda.arn
  handler       = "ec2_disk_cleanup.lambda_handler"
  runtime       = var.lambda_runtime
  filename      = local.lambda_zip_file

  source_code_hash = fileexists(local.lambda_zip_file) ? filebase64sha256(local.lambda_zip_file) : null

  memory_size = var.lambda_memory_mb
  timeout     = var.lambda_timeout_seconds

  environment {
    variables = {
      DISK_THRESHOLD_PERCENT  = tostring(var.disk_threshold_percent)
      LOG_FILE_RETENTION_DAYS = tostring(var.lambda_log_file_retention_days)
      TMP_FILE_RETENTION_DAYS = tostring(var.lambda_tmp_file_retention_days)
      REQUIRED_TAG_KEY        = var.required_tag_key
      REQUIRED_TAG_VALUE      = var.required_tag_value
      SNS_TOPIC_ARN           = aws_sns_topic.notifications.arn
      SSM_DOCUMENT_NAME       = var.ssm_document_name
      SSM_POLL_SECONDS        = tostring(var.ssm_poll_seconds)
      SSM_TIMEOUT_SECONDS     = tostring(var.ssm_timeout_seconds)
      SSM_WAIT_SECONDS        = tostring(var.ssm_wait_seconds)
    }
  }

  tags = local.common_tags

  depends_on = [
    aws_cloudwatch_log_group.lambda,
    aws_iam_role_policy.lambda
  ]
}
