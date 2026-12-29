resource "aws_guardduty_detector" "main" {
  enable                       = true
  finding_publishing_frequency = "FIFTEEN_MINUTES"

  tags = {
    Project   = "guardduty-eventbridge-alerting"
    ManagedBy = "Terraform"
  }
}

resource "aws_sns_topic" "findings" {
  name = var.alert_topic_name

  tags = {
    Project   = "guardduty-eventbridge-alerting"
    ManagedBy = "Terraform"
  }
}

resource "aws_cloudwatch_event_rule" "guardduty_findings" {
  name        = "guardduty-findings-minimum-severity"
  description = "Routes GuardDuty findings at or above the configured severity to SNS."

  event_pattern = jsonencode({
    source        = ["aws.guardduty"]
    "detail-type" = ["GuardDuty Finding"]
    detail        = {
      severity = [
        {
          numeric = [">=", var.minimum_severity]
        }
      ]
    }
  })

  tags = {
    Project   = "guardduty-eventbridge-alerting"
    ManagedBy = "Terraform"
  }
}

resource "aws_sns_topic_policy" "allow_eventbridge" {
  arn = aws_sns_topic.findings.arn

  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [
      {
        Sid       = "AllowEventBridgePublishFromGuardDutyRule"
        Effect    = "Allow"
        Principal = {
          Service = "events.amazonaws.com"
        }
        Action    = "sns:Publish"
        Resource  = aws_sns_topic.findings.arn
        Condition = {
          ArnEquals = {
            "aws:SourceArn" = aws_cloudwatch_event_rule.guardduty_findings.arn
          }
        }
      }
    ]
  })
}

resource "aws_cloudwatch_event_target" "findings_to_sns" {
  rule      = aws_cloudwatch_event_rule.guardduty_findings.name
  target_id = "guardduty-findings-sns"
  arn       = aws_sns_topic.findings.arn

  depends_on = [aws_sns_topic_policy.allow_eventbridge]
}
