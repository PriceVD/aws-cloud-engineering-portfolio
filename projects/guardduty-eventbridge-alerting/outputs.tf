output "guardduty_detector_id" {
  description = "ID of the GuardDuty detector."
  value       = aws_guardduty_detector.main.id
}

output "eventbridge_rule_arn" {
  description = "ARN of the EventBridge rule matching GuardDuty findings."
  value       = aws_cloudwatch_event_rule.guardduty_findings.arn
}

output "sns_topic_arn" {
  description = "ARN of the SNS topic receiving matching findings."
  value       = aws_sns_topic.findings.arn
}

output "minimum_severity" {
  description = "Minimum GuardDuty finding severity forwarded to SNS."
  value       = var.minimum_severity
}
