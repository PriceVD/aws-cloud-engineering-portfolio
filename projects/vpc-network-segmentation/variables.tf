variable "aws_region" {
  description = "AWS region in which to define the example VPC."
  type        = string
  default     = "af-south-1"
}

variable "name_prefix" {
  description = "Prefix applied to resource names."
  type        = string
  default     = "portfolio-segmented"
}

variable "vpc_cidr" {
  description = "IPv4 CIDR range for the VPC."
  type        = string
  default     = "10.20.0.0/16"

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block."
  }
}

variable "availability_zones" {
  description = "Two Availability Zones in the selected region."
  type        = list(string)
  default     = ["af-south-1a", "af-south-1b"]

  validation {
    condition     = length(var.availability_zones) == 2 && length(distinct(var.availability_zones)) == 2
    error_message = "Provide exactly two distinct Availability Zones."
  }
}

variable "public_subnet_cidrs" {
  description = "CIDR ranges for the two public ingress subnets."
  type        = list(string)
  default     = ["10.20.0.0/24", "10.20.1.0/24"]

  validation {
    condition     = length(var.public_subnet_cidrs) == 2 && length(distinct(var.public_subnet_cidrs)) == 2 && alltrue([for cidr in var.public_subnet_cidrs : can(cidrnetmask(cidr))])
    error_message = "Provide exactly two distinct, valid IPv4 public subnet CIDRs."
  }
}

variable "app_subnet_cidrs" {
  description = "CIDR ranges for the two private application subnets."
  type        = list(string)
  default     = ["10.20.10.0/24", "10.20.11.0/24"]

  validation {
    condition     = length(var.app_subnet_cidrs) == 2 && length(distinct(var.app_subnet_cidrs)) == 2 && alltrue([for cidr in var.app_subnet_cidrs : can(cidrnetmask(cidr))])
    error_message = "Provide exactly two distinct, valid IPv4 application subnet CIDRs."
  }
}

variable "data_subnet_cidrs" {
  description = "CIDR ranges for the two isolated data subnets."
  type        = list(string)
  default     = ["10.20.20.0/24", "10.20.21.0/24"]

  validation {
    condition     = length(var.data_subnet_cidrs) == 2 && length(distinct(var.data_subnet_cidrs)) == 2 && alltrue([for cidr in var.data_subnet_cidrs : can(cidrnetmask(cidr))])
    error_message = "Provide exactly two distinct, valid IPv4 data subnet CIDRs."
  }
}

variable "allowed_ingress_cidrs" {
  description = "IPv4 CIDRs allowed to reach the ingress security group on TCP 443."
  type        = list(string)

  validation {
    condition     = length(var.allowed_ingress_cidrs) > 0 && alltrue([for cidr in var.allowed_ingress_cidrs : can(cidrnetmask(cidr))])
    error_message = "Provide at least one valid IPv4 CIDR for HTTPS ingress."
  }
}

variable "app_port" {
  description = "TCP port used between ingress and application tiers."
  type        = number
  default     = 8080

  validation {
    condition     = var.app_port >= 1 && var.app_port <= 65535
    error_message = "app_port must be between 1 and 65535."
  }
}

variable "database_port" {
  description = "TCP port used between application and data tiers (PostgreSQL example)."
  type        = number
  default     = 5432

  validation {
    condition     = var.database_port >= 1 && var.database_port <= 65535
    error_message = "database_port must be between 1 and 65535."
  }
}

variable "tags" {
  description = "Tags applied to supported resources."
  type        = map(string)
  default = {
    Project     = "vpc-network-segmentation"
    Environment = "portfolio"
    ManagedBy   = "Terraform"
  }
}
