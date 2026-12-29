variable "aws_region" {
  description = "Region in which the example secret is created."
  type        = string
  default     = "af-south-1"
}
variable "secret_name" {
  description = "Name for the metadata-only Secrets Manager secret."
  type        = string
  default     = "portfolio/application/database-credentials"
  validation {
    condition     = length(var.secret_name) >= 1 && length(var.secret_name) <= 512
    error_message = "secret_name must be between 1 and 512 characters."
  }
}
variable "skip_aws_provider_validation" {
  description = "Skip live AWS credential and account checks for offline CI validation only."
  type        = bool
  default     = false
}
