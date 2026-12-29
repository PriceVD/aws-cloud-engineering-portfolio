resource "aws_cloudwatch_log_group" "vpc_flow_logs" {
  name              = "/aws/vpc/flow-logs/${var.vpc_id}"
  retention_in_days = var.log_retention_days
}
resource "aws_iam_role" "vpc_flow_logs" {
  name = "vpc-flow-logs-delivery-${var.vpc_id}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "vpc-flow-logs.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}
resource "aws_iam_role_policy" "vpc_flow_logs" {
  name = "write-vpc-flow-logs"
  role = aws_iam_role.vpc_flow_logs.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = ["logs:CreateLogStream", "logs:PutLogEvents", "logs:DescribeLogGroups", "logs:DescribeLogStreams"]
      Resource = [
        aws_cloudwatch_log_group.vpc_flow_logs.arn,
        "${aws_cloudwatch_log_group.vpc_flow_logs.arn}:*"
      ]
    }]
  })
}
resource "aws_flow_log" "vpc" {
  vpc_id                   = var.vpc_id
  traffic_type             = "ALL"
  log_destination_type     = "cloud-watch-logs"
  log_destination          = aws_cloudwatch_log_group.vpc_flow_logs.arn
  iam_role_arn             = aws_iam_role.vpc_flow_logs.arn
  max_aggregation_interval = 60
  depends_on               = [aws_iam_role_policy.vpc_flow_logs]
}
resource "aws_cloudwatch_log_metric_filter" "rejected_traffic" {
  name           = "vpc-rejected-traffic"
  log_group_name = aws_cloudwatch_log_group.vpc_flow_logs.name
  pattern        = "[version, account_id, interface_id, srcaddr, dstaddr, srcport, dstport, protocol, packets, bytes, start, end, action = REJECT, log_status]"
  metric_transformation {
    name      = "RejectedFlowLogRecords"
    namespace = "Portfolio/VPCFlowLogs"
    value     = "1"
  }
}
resource "aws_sns_topic" "security_alerts" {
  name = "vpc-flow-log-security-alerts"
}
resource "aws_cloudwatch_metric_alarm" "rejected_traffic" {
  alarm_name          = "vpc-rejected-flow-traffic"
  alarm_description   = "Rejected VPC flow-log records exceeded the configured threshold."
  namespace           = aws_cloudwatch_log_metric_filter.rejected_traffic.metric_transformation[0].namespace
  metric_name         = aws_cloudwatch_log_metric_filter.rejected_traffic.metric_transformation[0].name
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = var.rejected_traffic_alarm_threshold
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.security_alerts.arn]
}
