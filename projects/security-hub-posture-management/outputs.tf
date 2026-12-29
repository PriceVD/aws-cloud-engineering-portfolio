output "securityhub_account_id" {
  description = "Account identifier configured for Security Hub."
  value       = aws_securityhub_account.this.id
}
output "standards_subscription_arn" {
  description = "AWS Foundational Security Best Practices subscription ARN."
  value       = aws_securityhub_standards_subscription.foundational.id
}
output "eventbridge_rule_arn" {
  description = "EventBridge rule matching new high-severity Security Hub findings."
  value       = aws_cloudwatch_event_rule.high_severity_findings.arn
}
output "sns_topic_arn" {
  description = "SNS topic receiving findings; no subscription is created."
  value       = aws_sns_topic.security_findings.arn
}
