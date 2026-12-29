variable "aws_region" {
  description = "AWS Region in which to enable GuardDuty and configure alert routing."
  type        = string
  default     = "af-south-1"
}

variable "alert_topic_name" {
  description = "Name of the SNS topic receiving GuardDuty findings."
  type        = string
  default     = "guardduty-security-findings"
}

variable "minimum_severity" {
  description = "Minimum GuardDuty finding severity to forward (1 through 10)."
  type        = number
  default     = 4

  validation {
    condition     = var.minimum_severity >= 1 && var.minimum_severity <= 10
    error_message = "minimum_severity must be between 1 and 10."
  }
}

variable "skip_aws_provider_validation" {
  description = "Skip live AWS credential and account checks for offline CI validation only."
  type        = bool
  default     = false
}
