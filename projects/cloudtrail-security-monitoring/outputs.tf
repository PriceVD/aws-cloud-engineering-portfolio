output "cloudtrail_arn" {
  description = "ARN of the multi-Region CloudTrail trail."
  value       = aws_cloudtrail.security.arn
}
output "cloudtrail_bucket_name" {
  description = "S3 bucket receiving CloudTrail log files."
  value       = aws_s3_bucket.cloudtrail.id
}
output "cloudwatch_log_group_name" {
  description = "CloudWatch Logs group receiving CloudTrail management events."
  value       = aws_cloudwatch_log_group.cloudtrail.name
}
output "security_alert_topic_arn" {
  description = "SNS topic targeted by the security metric alarms. No subscriptions are created."
  value       = aws_sns_topic.security_alerts.arn
}
output "security_alarm_names" {
  description = "CloudWatch alarm names for the configured security event patterns."
  value       = [for alarm in aws_cloudwatch_metric_alarm.security_events : alarm.alarm_name]
}
