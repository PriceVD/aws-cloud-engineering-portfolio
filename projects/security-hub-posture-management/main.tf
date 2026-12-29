locals {
  standards_subscription_arn = "arn:aws:securityhub:${var.aws_region}:${var.account_id}:subscription/aws-foundational-security-best-practices/v/1.0.0"
}
resource "aws_securityhub_account" "this" {
  enable_default_standards         = false
  control_finding_generator        = "SECURITY_CONTROL"
  auto_enable_controls             = true
}
resource "aws_securityhub_standards_subscription" "foundational" {
  standards_arn = local.standards_subscription_arn
  depends_on    = [aws_securityhub_account.this]
}
resource "aws_sns_topic" "security_findings" {
  name = "security-hub-high-severity-findings"
}
resource "aws_cloudwatch_event_rule" "high_severity_findings" {
  name        = "security-hub-high-severity-findings"
  description = "Route new high and critical Security Hub findings for triage."
  event_pattern = jsonencode({
    source        = ["aws.securityhub"]
    "detail-type" = ["Security Hub Findings - Imported"]
    detail = {
      findings = {
        Severity = {
          Label = var.minimum_severity_label == "CRITICAL" ? ["CRITICAL"] : ["HIGH", "CRITICAL"]
        }
        Workflow = {
          Status = ["NEW"]
        }
        RecordState = ["ACTIVE"]
      }
    }
  })
}
resource "aws_sns_topic_policy" "allow_eventbridge" {
  arn = aws_sns_topic.security_findings.arn
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid    = "AllowEventBridgePublishFromRule"
      Effect = "Allow"
      Principal = { Service = "events.amazonaws.com" }
      Action   = "sns:Publish"
      Resource = aws_sns_topic.security_findings.arn
      Condition = {
        ArnEquals = {
          "aws:SourceArn" = aws_cloudwatch_event_rule.high_severity_findings.arn
        }
      }
    }]
  })
}
resource "aws_cloudwatch_event_target" "security_findings" {
  rule      = aws_cloudwatch_event_rule.high_severity_findings.name
  target_id = "security-hub-findings-sns"
  arn       = aws_sns_topic.security_findings.arn
  depends_on = [aws_sns_topic_policy.allow_eventbridge]
}
