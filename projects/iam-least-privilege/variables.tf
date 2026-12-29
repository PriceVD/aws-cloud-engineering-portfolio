variable "aws_region" {
  description = "AWS Region used by the provider. IAM is global, but the provider requires a region."
  type        = string
  default     = "af-south-1"
}

variable "role_name" {
  description = "Name for the EC2 workload IAM role."
  type        = string
  default     = "portfolio-ec2-s3-readonly"
}

variable "bucket_name" {
  description = "Name of an existing S3 bucket the workload is allowed to read."
  type        = string

  validation {
    condition     = length(var.bucket_name) >= 3 && length(var.bucket_name) <= 63
    error_message = "bucket_name must be between 3 and 63 characters."
  }
}

variable "tags" {
  description = "Tags applied to IAM resources."
  type        = map(string)
  default = {
    Project     = "iam-least-privilege"
    Environment = "portfolio"
    ManagedBy   = "Terraform"
  }
}

locals {
  bucket_arn = "arn:aws:s3:::${var.bucket_name}"
}
