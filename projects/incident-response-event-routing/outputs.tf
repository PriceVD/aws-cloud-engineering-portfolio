output "triage_queue_url" {
  description = "SQS queue URL for incident triage events."
  value       = aws_sqs_queue.triage.url
}
output "triage_queue_arn" {
  description = "SQS queue ARN for incident triage events."
  value       = aws_sqs_queue.triage.arn
}
output "dead_letter_queue_arn" {
  description = "Dead-letter queue ARN for failed event deliveries."
  value       = aws_sqs_queue.dead_letter.arn
}
output "console_login_rule_arn" {
  description = "EventBridge rule ARN for failed console sign-ins."
  value       = aws_cloudwatch_event_rule.console_login_failure.arn
}
output "unauthorized_api_rule_arn" {
  description = "EventBridge rule ARN for unauthorized API calls."
  value       = aws_cloudwatch_event_rule.unauthorized_api_calls.arn
}
output "operations_alert_topic_arn" {
  description = "SNS topic receiving dead-letter queue alarm actions; no subscription is created."
  value       = aws_sns_topic.incident_operations.arn
}
