variable "aws_region" {
  description = "Region where the incident event-routing resources are created."
  type        = string
  default     = "af-south-1"
}
variable "queue_message_retention_seconds" {
  description = "Retention period for triage queue messages."
  type        = number
  default     = 1209600
  validation {
    condition     = var.queue_message_retention_seconds >= 60 && var.queue_message_retention_seconds <= 1209600
    error_message = "Queue retention must be between 60 and 1209600 seconds."
  }
}
variable "skip_aws_provider_validation" {
  description = "Skip live AWS credential and account checks for offline CI validation only."
  type        = bool
  default     = false
}
