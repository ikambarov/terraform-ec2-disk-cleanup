resource "aws_sns_topic" "notifications" {
  name = "${local.name}-notifications"
  tags = local.common_tags
}

resource "aws_sns_topic_subscription" "email" {
  for_each = toset(var.sns_email_endpoints)

  topic_arn = aws_sns_topic.notifications.arn
  protocol  = "email"
  endpoint  = each.value
}

resource "aws_sns_topic_subscription" "https" {
  for_each = toset(var.sns_https_endpoints)

  topic_arn = aws_sns_topic.notifications.arn
  protocol  = "https"
  endpoint  = each.value
}
