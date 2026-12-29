variable "aws_region" {
  description = "AWS Region in which AWS Config and its managed rules are configured."
  type        = string
  default     = "af-south-1"
}

variable "account_id" {
  description = "12-digit AWS account ID used to scope the AWS Config delivery bucket policy. Replace the example before deployment."
  type        = string
  default     = "123456789012"

  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "account_id must be a 12-digit AWS account ID."
  }
}

variable "config_bucket_name" {
  description = "Globally unique S3 bucket name for AWS Config snapshots and configuration history. Replace the example before deployment."
  type        = string
  default     = "replace-with-globally-unique-config-bucket"

  validation {
    condition     = length(var.config_bucket_name) >= 3 && length(var.config_bucket_name) <= 63 && can(regex("^[a-z0-9][a-z0-9.-]*[a-z0-9]$", var.config_bucket_name))
    error_message = "config_bucket_name must be a 3-63 character lowercase S3-compatible bucket name."
  }
}

variable "skip_aws_provider_validation" {
  description = "Skip live AWS credential and account checks for offline CI validation only."
  type        = bool
  default     = false
}
