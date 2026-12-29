resource "aws_sqs_queue" "dead_letter" {
  name                      = "security-incident-events-dlq"
  message_retention_seconds = 1209600
  sqs_managed_sse_enabled   = true
}
resource "aws_sqs_queue" "triage" {
  name                       = "security-incident-events"
  message_retention_seconds  = var.queue_message_retention_seconds
  visibility_timeout_seconds = 60
  sqs_managed_sse_enabled    = true
  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dead_letter.arn
    maxReceiveCount     = 5
  })
}
resource "aws_cloudwatch_event_rule" "console_login_failure" {
  name        = "security-console-login-failure"
  description = "Capture failed AWS console sign-in events for incident triage."
  event_pattern = jsonencode({
    source        = ["aws.signin"]
    "detail-type" = ["AWS Console Sign In via CloudTrail"]
    detail = {
      eventName = ["ConsoleLogin"]
      responseElements = {
        ConsoleLogin = ["Failure"]
      }
    }
  })
}
resource "aws_cloudwatch_event_rule" "unauthorized_api_calls" {
  name        = "security-unauthorized-api-calls"
  description = "Capture API calls rejected with common authorization errors."
  event_pattern = jsonencode({
    "detail-type" = ["AWS API Call via CloudTrail"]
    detail = {
      errorCode = [
        { prefix = "AccessDenied" },
        { prefix = "UnauthorizedOperation" }
      ]
    }
  })
}
resource "aws_sqs_queue_policy" "allow_eventbridge" {
  queue_url = aws_sqs_queue.triage.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "AllowNamedEventBridgeRules"
      Effect    = "Allow"
      Principal = { Service = "events.amazonaws.com" }
      Action    = "sqs:SendMessage"
      Resource  = aws_sqs_queue.triage.arn
      Condition = {
        ArnEquals = {
          "aws:SourceArn" = [
            aws_cloudwatch_event_rule.console_login_failure.arn,
            aws_cloudwatch_event_rule.unauthorized_api_calls.arn
          ]
        }
      }
    }]
  })
}
resource "aws_sqs_queue_policy" "allow_eventbridge_dlq" {
  queue_url = aws_sqs_queue.dead_letter.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "AllowEventBridgeDeadLetterDelivery"
      Effect    = "Allow"
      Principal = { Service = "events.amazonaws.com" }
      Action    = "sqs:SendMessage"
      Resource  = aws_sqs_queue.dead_letter.arn
      Condition = {
        ArnEquals = {
          "aws:SourceArn" = [
            aws_cloudwatch_event_rule.console_login_failure.arn,
            aws_cloudwatch_event_rule.unauthorized_api_calls.arn
          ]
        }
      }
    }]
  })
}
resource "aws_cloudwatch_event_target" "console_login_failure" {
  rule      = aws_cloudwatch_event_rule.console_login_failure.name
  target_id = "incident-triage-queue"
  arn       = aws_sqs_queue.triage.arn
  dead_letter_config {
    arn = aws_sqs_queue.dead_letter.arn
  }
  depends_on = [
    aws_sqs_queue_policy.allow_eventbridge,
    aws_sqs_queue_policy.allow_eventbridge_dlq
  ]
}
resource "aws_cloudwatch_event_target" "unauthorized_api_calls" {
  rule      = aws_cloudwatch_event_rule.unauthorized_api_calls.name
  target_id = "incident-triage-queue"
  arn       = aws_sqs_queue.triage.arn
  dead_letter_config {
    arn = aws_sqs_queue.dead_letter.arn
  }
  depends_on = [
    aws_sqs_queue_policy.allow_eventbridge,
    aws_sqs_queue_policy.allow_eventbridge_dlq
  ]
}
resource "aws_sns_topic" "incident_operations" {
  name = "security-incident-operations-alerts"
}
resource "aws_cloudwatch_metric_alarm" "delivery_failures" {
  alarm_name        = "security-incident-event-delivery-failures"
  alarm_description = "One or more incident events could not be delivered to the triage queue."
  namespace         = "AWS/SQS"
  metric_name       = "ApproximateNumberOfMessagesVisible"
  dimensions = {
    QueueName = aws_sqs_queue.dead_letter.name
  }
  statistic           = "Maximum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.incident_operations.arn]
}
