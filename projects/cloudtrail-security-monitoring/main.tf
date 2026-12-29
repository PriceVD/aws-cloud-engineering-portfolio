locals {
  trail_arn = "arn:aws:cloudtrail:${var.aws_region}:${var.account_id}:trail/${var.trail_name}"
  security_event_metrics = {
    failed_console_logins = {
      pattern = "{ ($.eventName = \"ConsoleLogin\") && ($.responseElements.ConsoleLogin = \"Failure\") }"
      name    = "FailedConsoleLogins"
      alarm   = "Failed console login attempts"
    }
    root_account_activity = {
      pattern = "{ $.userIdentity.type = \"Root\" }"
      name    = "RootAccountActivity"
      alarm   = "Root account activity detected"
    }
    unauthorized_api_calls = {
      pattern = "{ ($.errorCode = \"AccessDenied\") || ($.errorCode = \"UnauthorizedOperation\") }"
      name    = "UnauthorizedApiCalls"
      alarm   = "Unauthorized API calls detected"
    }
    iam_policy_changes = {
      pattern = "{ ($.eventSource = \"iam.amazonaws.com\") && (($.eventName = \"CreateAccessKey\") || ($.eventName = \"CreateLoginProfile\") || ($.eventName = \"PutUserPolicy\") || ($.eventName = \"AttachUserPolicy\") || ($.eventName = \"PutRolePolicy\") || ($.eventName = \"AttachRolePolicy\")) }"
      name    = "IamPolicyChanges"
      alarm   = "IAM access or policy changes detected"
    }
    security_group_changes = {
      pattern = "{ ($.eventSource = \"ec2.amazonaws.com\") && (($.eventName = \"AuthorizeSecurityGroupIngress\") || ($.eventName = \"AuthorizeSecurityGroupEgress\") || ($.eventName = \"RevokeSecurityGroupIngress\") || ($.eventName = \"RevokeSecurityGroupEgress\")) }"
      name    = "SecurityGroupChanges"
      alarm   = "Security group rule changes detected"
    }
  }
}
resource "aws_s3_bucket" "cloudtrail" {
  bucket        = var.bucket_name
  force_destroy = false
  tags = {
    Name        = var.bucket_name
    Environment = "security-monitoring"
    ManagedBy   = "Terraform"
  }
}
resource "aws_s3_bucket_public_access_block" "cloudtrail" {
  bucket                  = aws_s3_bucket.cloudtrail.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
resource "aws_s3_bucket_versioning" "cloudtrail" {
  bucket = aws_s3_bucket.cloudtrail.id
  versioning_configuration {
    status = "Enabled"
  }
}
resource "aws_s3_bucket_server_side_encryption_configuration" "cloudtrail" {
  bucket = aws_s3_bucket.cloudtrail.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
resource "aws_s3_bucket_policy" "cloudtrail" {
  bucket = aws_s3_bucket.cloudtrail.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AWSCloudTrailAclCheck"
        Effect    = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action    = "s3:GetBucketAcl"
        Resource  = aws_s3_bucket.cloudtrail.arn
        Condition = { StringEquals = { "aws:SourceArn" = local.trail_arn } }
      },
      {
        Sid       = "AWSCloudTrailWrite"
        Effect    = "Allow"
        Principal = { Service = "cloudtrail.amazonaws.com" }
        Action    = "s3:PutObject"
        Resource  = "${aws_s3_bucket.cloudtrail.arn}/AWSLogs/${var.account_id}/*"
        Condition = {
          StringEquals = {
            "s3:x-amz-acl"  = "bucket-owner-full-control"
            "aws:SourceArn" = local.trail_arn
          }
        }
      },
      {
        Sid       = "DenyInsecureTransport"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"
        Resource = [
          aws_s3_bucket.cloudtrail.arn,
          "${aws_s3_bucket.cloudtrail.arn}/*"
        ]
        Condition = { Bool = { "aws:SecureTransport" = "false" } }
      }
    ]
  })
}
resource "aws_cloudwatch_log_group" "cloudtrail" {
  name              = var.log_group_name
  retention_in_days = 90
  tags = {
    Name      = var.log_group_name
    ManagedBy = "Terraform"
  }
}
resource "aws_iam_role" "cloudtrail_cloudwatch" {
  name = "${var.trail_name}-cloudwatch-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "cloudtrail.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}
resource "aws_iam_role_policy" "cloudtrail_cloudwatch" {
  name = "${var.trail_name}-cloudwatch-policy"
  role = aws_iam_role.cloudtrail_cloudwatch.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
      Resource = "${aws_cloudwatch_log_group.cloudtrail.arn}:*"
    }]
  })
}
resource "aws_cloudtrail" "security" {
  name                          = var.trail_name
  s3_bucket_name                = aws_s3_bucket.cloudtrail.id
  include_global_service_events = true
  is_multi_region_trail         = true
  enable_logging                = true
  enable_log_file_validation    = true
  cloud_watch_logs_group_arn    = "${aws_cloudwatch_log_group.cloudtrail.arn}:*"
  cloud_watch_logs_role_arn     = aws_iam_role.cloudtrail_cloudwatch.arn
  event_selector {
    read_write_type           = "All"
    include_management_events = true
  }
  depends_on = [
    aws_s3_bucket_policy.cloudtrail,
    aws_iam_role_policy.cloudtrail_cloudwatch
  ]
  tags = {
    Name      = var.trail_name
    ManagedBy = "Terraform"
  }
}
resource "aws_cloudwatch_log_metric_filter" "security_events" {
  for_each       = local.security_event_metrics
  name           = "${var.project_name}-${each.value.name}"
  log_group_name = aws_cloudwatch_log_group.cloudtrail.name
  pattern        = each.value.pattern
  metric_transformation {
    name      = each.value.name
    namespace = var.project_name
    value     = "1"
  }
}
resource "aws_sns_topic" "security_alerts" {
  name = "${var.project_name}-alerts"
  tags = {
    Name      = "${var.project_name}-alerts"
    ManagedBy = "Terraform"
  }
}
resource "aws_cloudwatch_metric_alarm" "security_events" {
  for_each            = local.security_event_metrics
  alarm_name          = "${var.project_name}-${each.value.name}"
  alarm_description   = each.value.alarm
  namespace           = var.project_name
  metric_name         = each.value.name
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.security_alerts.arn]
  ok_actions          = [aws_sns_topic.security_alerts.arn]
  depends_on          = [aws_cloudwatch_log_metric_filter.security_events]
}
