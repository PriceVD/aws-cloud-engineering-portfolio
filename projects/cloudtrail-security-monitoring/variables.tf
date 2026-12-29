variable "aws_region" {
  description = "AWS Region in which the CloudTrail supporting resources are created."
  type        = string
  default     = "af-south-1"
}
variable "project_name" {
  description = "Prefix used for CloudWatch metric namespaces and resource naming."
  type        = string
  default     = "cloudtrail-security-monitoring"
}
variable "account_id" {
  description = "12-digit AWS account ID used to scope the CloudTrail S3 bucket policy. Replace the example value before deployment."
  type        = string
  default     = "123456789012"
  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "account_id must be a 12-digit AWS account ID."
  }
}
variable "bucket_name" {
  description = "Globally unique S3 bucket name for CloudTrail log delivery. Replace the example value before deployment."
  type        = string
  default     = "replace-with-unique-cloudtrail-log-bucket"
}
variable "trail_name" {
  description = "Name of the multi-Region CloudTrail trail."
  type        = string
  default     = "security-monitoring-trail"
}
variable "log_group_name" {
  description = "CloudWatch Logs log group receiving CloudTrail management events."
  type        = string
  default     = "/aws/cloudtrail/security-monitoring"
}

variable "skip_aws_provider_validation" {
  description = "Skip AWS credential, account ID and metadata checks for an offline plan only. Keep false for normal use."
  type        = bool
  default     = false
}
