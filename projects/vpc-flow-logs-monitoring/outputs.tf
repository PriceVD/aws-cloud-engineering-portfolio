output "flow_log_id" {
  description = "VPC Flow Logs resource ID."
  value       = aws_flow_log.vpc.id
}
output "cloudwatch_log_group_name" {
  description = "CloudWatch Logs group receiving VPC Flow Logs."
  value       = aws_cloudwatch_log_group.vpc_flow_logs.name
}
output "rejected_traffic_alarm_name" {
  description = "CloudWatch alarm for rejected flow-log records."
  value       = aws_cloudwatch_metric_alarm.rejected_traffic.alarm_name
}
output "sns_topic_arn" {
  description = "SNS topic receiving alarm actions; no subscription is created."
  value       = aws_sns_topic.security_alerts.arn
}
