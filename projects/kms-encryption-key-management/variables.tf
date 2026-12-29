variable "aws_region" {
  description = "AWS Region for the KMS key and encrypted S3 bucket."
  type        = string
  default     = "af-south-1"
}
variable "account_id" {
  description = "12-digit AWS account ID used in the KMS key policy. Replace the example before deployment."
  type        = string
  default     = "123456789012"

  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "account_id must be a 12-digit AWS account ID."
  }
}

variable "kms_key_deletion_window_in_days" {
  description = "Waiting period before a scheduled KMS key deletion."
  type        = number
  default     = 30
  validation {
    condition     = var.kms_key_deletion_window_in_days >= 7 && var.kms_key_deletion_window_in_days <= 30
    error_message = "The KMS key deletion window must be between 7 and 30 days."
  }
}
variable "encrypted_bucket_name" {
  description = "Globally unique S3 bucket name for the example encrypted data bucket."
  type        = string
  default     = "replace-with-globally-unique-kms-bucket"
  validation {
    condition     = length(var.encrypted_bucket_name) >= 3 && length(var.encrypted_bucket_name) <= 63 && can(regex("^[a-z0-9][a-z0-9.-]*[a-z0-9]$", var.encrypted_bucket_name))
    error_message = "encrypted_bucket_name must be a 3-63 character lowercase S3-compatible bucket name."
  }
}
variable "skip_aws_provider_validation" {
  description = "Skip live AWS credential and account checks for offline CI validation only."
  type        = bool
  default     = false
}
