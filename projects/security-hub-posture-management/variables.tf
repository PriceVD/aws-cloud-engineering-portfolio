variable "aws_region" {
  description = "AWS Region in which Security Hub is enabled."
  type        = string
  default     = "af-south-1"
}
variable "account_id" {
  description = "12-digit AWS account ID used to construct the standards subscription ARN."
  type        = string
  default     = "123456789012"
  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "account_id must be a 12-digit AWS account ID."
  }
}
variable "minimum_severity_label" {
  description = "Minimum Security Hub finding severity label routed to the alert topic."
  type        = string
  default     = "HIGH"
  validation {
    condition     = contains(["HIGH", "CRITICAL"], var.minimum_severity_label)
    error_message = "minimum_severity_label must be HIGH or CRITICAL."
  }
}
variable "skip_aws_provider_validation" {
  description = "Skip live AWS credential and account checks for offline CI validation only."
  type        = bool
  default     = false
}
