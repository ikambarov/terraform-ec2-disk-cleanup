resource "aws_cloudwatch_metric_alarm" "root_disk_used_percent" {
  alarm_name          = "${local.name}-root-disk-used-percent"
  alarm_description   = "Root disk usage is above ${var.disk_threshold_percent}% on ${aws_instance.cleanup_target.id}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.alarm_evaluation_periods
  threshold           = var.disk_threshold_percent
  treat_missing_data  = "missing"

  namespace   = "CWAgent"
  metric_name = "disk_used_percent"
  statistic   = "Average"
  period      = var.alarm_period_seconds
  unit        = "Percent"

  dimensions = {
    InstanceId = aws_instance.cleanup_target.id
    path       = "/"
  }

  tags = local.common_tags
}

resource "aws_cloudwatch_event_rule" "alarm_state_change" {
  name        = "${local.name}-disk-alarm-to-lambda"
  description = "Invoke disk cleanup Lambda when the root disk CloudWatch alarm enters ALARM."

  event_pattern = jsonencode({
    source        = ["aws.cloudwatch"]
    "detail-type" = ["CloudWatch Alarm State Change"]
    resources     = [aws_cloudwatch_metric_alarm.root_disk_used_percent.arn]
    detail = {
      state = {
        value = ["ALARM"]
      }
    }
  })

  tags = local.common_tags
}

resource "aws_cloudwatch_event_target" "lambda" {
  rule      = aws_cloudwatch_event_rule.alarm_state_change.name
  target_id = "invoke-${aws_lambda_function.cleanup.function_name}"
  arn       = aws_lambda_function.cleanup.arn
}

resource "aws_lambda_permission" "allow_eventbridge" {
  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.cleanup.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.alarm_state_change.arn
}
