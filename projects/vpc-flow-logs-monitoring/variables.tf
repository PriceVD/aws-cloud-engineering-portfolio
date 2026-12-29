variable "aws_region" {
  description = "Region containing the VPC to monitor."
  type        = string
  default     = "af-south-1"
}
variable "vpc_id" {
  description = "Existing VPC ID to monitor. Supply a real VPC ID before deployment."
  type        = string
  default     = "vpc-0123456789abcdef0"
  validation {
    condition     = can(regex("^vpc-[0-9a-fA-F]{8}([0-9a-fA-F]{9})?$", var.vpc_id))
    error_message = "vpc_id must be a syntactically valid VPC ID."
  }
}
variable "log_retention_days" {
  description = "CloudWatch Logs retention period."
  type        = number
  default     = 90
  validation {
    condition     = contains([30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1827, 3653], var.log_retention_days)
    error_message = "Choose a supported CloudWatch Logs retention period."
  }
}
variable "rejected_traffic_alarm_threshold" {
  description = "Number of rejected flow-log records per evaluation period that triggers an alarm."
  type        = number
  default     = 1
  validation {
    condition     = var.rejected_traffic_alarm_threshold >= 1
    error_message = "The alarm threshold must be at least 1."
  }
}
variable "skip_aws_provider_validation" {
  description = "Skip live AWS credential and account checks for offline CI validation only."
  type        = bool
  default     = false
}
