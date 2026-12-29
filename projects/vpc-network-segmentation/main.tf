terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

locals {
  all_subnet_cidrs = concat(
    var.public_subnet_cidrs,
    var.app_subnet_cidrs,
    var.data_subnet_cidrs
  )

  # Convert IPv4 CIDRs into numeric start/end addresses using Terraform built-ins.
  vpc_start = sum([
    for index, octet in split(".", cidrhost(var.vpc_cidr, 0)) :
    tonumber(octet) * pow(256, 3 - index)
  ])
  vpc_end = local.vpc_start + pow(2, 32 - tonumber(split("/", var.vpc_cidr)[1])) - 1

  subnet_ranges = [
    for cidr in local.all_subnet_cidrs : {
      start = sum([
        for index, octet in split(".", cidrhost(cidr, 0)) :
        tonumber(octet) * pow(256, 3 - index)
      ])
      end = sum([
        for index, octet in split(".", cidrhost(cidr, 0)) :
        tonumber(octet) * pow(256, 3 - index)
      ]) + pow(2, 32 - tonumber(split("/", cidr)[1])) - 1
    }
  ]

  subnet_cidrs_within_vpc = alltrue([
    for subnet in local.subnet_ranges :
    subnet.start >= local.vpc_start && subnet.end <= local.vpc_end
  ])

  subnet_cidrs_non_overlapping = alltrue(flatten([
    for i, subnet in local.subnet_ranges : [
      for j, other in local.subnet_ranges :
      i >= j ? true : subnet.end < other.start || other.end < subnet.start
    ]
  ]))

  subnets = {
    public_a = {
      cidr = var.public_subnet_cidrs[0]
      az   = var.availability_zones[0]
      tier = "public"
    }
    public_b = {
      cidr = var.public_subnet_cidrs[1]
      az   = var.availability_zones[1]
      tier = "public"
    }
    app_a = {
      cidr = var.app_subnet_cidrs[0]
      az   = var.availability_zones[0]
      tier = "app"
    }
    app_b = {
      cidr = var.app_subnet_cidrs[1]
      az   = var.availability_zones[1]
      tier = "app"
    }
    data_a = {
      cidr = var.data_subnet_cidrs[0]
      az   = var.availability_zones[0]
      tier = "data"
    }
    data_b = {
      cidr = var.data_subnet_cidrs[1]
      az   = var.availability_zones[1]
      tier = "data"
    }
  }
}

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  lifecycle {
    precondition {
      condition     = local.subnet_cidrs_within_vpc
      error_message = "Every public, application, and data subnet CIDR must be fully contained within vpc_cidr."
    }

    precondition {
      condition     = local.subnet_cidrs_non_overlapping
      error_message = "All public, application, and data subnet CIDRs must be non-overlapping."
    }
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-vpc"
  })
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-igw"
  })
}

resource "aws_subnet" "tier" {
  for_each = local.subnets

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = false

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-${each.key}"
    Tier = each.value.tier
  })
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-public-rt"
  })
}

resource "aws_route" "public_default" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}

resource "aws_route_table_association" "public" {
  for_each = toset(["public_a", "public_b"])

  subnet_id      = aws_subnet.tier[each.key].id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table" "app" {
  vpc_id = aws_vpc.main.id

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-app-rt"
    Tier = "app"
  })
}

resource "aws_route_table_association" "app" {
  for_each = toset(["app_a", "app_b"])

  subnet_id      = aws_subnet.tier[each.key].id
  route_table_id = aws_route_table.app.id
}

resource "aws_route_table" "data" {
  vpc_id = aws_vpc.main.id

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-data-rt"
    Tier = "data"
  })
}

resource "aws_route_table_association" "data" {
  for_each = toset(["data_a", "data_b"])

  subnet_id      = aws_subnet.tier[each.key].id
  route_table_id = aws_route_table.data.id
}

resource "aws_security_group" "ingress" {
  name        = "${var.name_prefix}-ingress-sg"
  description = "HTTPS entry from approved CIDR ranges"
  vpc_id      = aws_vpc.main.id
  egress      = []

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-ingress-sg"
    Tier = "ingress"
  })
}

resource "aws_security_group" "app" {
  name        = "${var.name_prefix}-app-sg"
  description = "Application traffic only from the ingress security group"
  vpc_id      = aws_vpc.main.id
  egress      = []

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-app-sg"
    Tier = "app"
  })
}

resource "aws_security_group" "data" {
  name        = "${var.name_prefix}-data-sg"
  description = "Database traffic only from the application security group"
  vpc_id      = aws_vpc.main.id
  egress      = []

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-data-sg"
    Tier = "data"
  })
}

resource "aws_vpc_security_group_ingress_rule" "https" {
  for_each = toset(var.allowed_ingress_cidrs)

  security_group_id = aws_security_group.ingress.id
  description       = "HTTPS from approved ingress CIDR"
  cidr_ipv4         = each.value
  from_port         = 443
  ip_protocol       = "tcp"
  to_port           = 443
}

resource "aws_vpc_security_group_ingress_rule" "app_from_ingress" {
  security_group_id            = aws_security_group.app.id
  description                  = "Application traffic from ingress tier"
  referenced_security_group_id = aws_security_group.ingress.id
  from_port                    = var.app_port
  ip_protocol                  = "tcp"
  to_port                      = var.app_port
}

resource "aws_vpc_security_group_egress_rule" "ingress_to_app" {
  security_group_id            = aws_security_group.ingress.id
  description                  = "Forward traffic to application tier"
  referenced_security_group_id = aws_security_group.app.id
  from_port                    = var.app_port
  ip_protocol                  = "tcp"
  to_port                      = var.app_port
}

resource "aws_vpc_security_group_ingress_rule" "data_from_app" {
  security_group_id            = aws_security_group.data.id
  description                  = "Database traffic from application tier"
  referenced_security_group_id = aws_security_group.app.id
  from_port                    = var.database_port
  ip_protocol                  = "tcp"
  to_port                      = var.database_port
}

resource "aws_vpc_security_group_egress_rule" "app_to_data" {
  security_group_id            = aws_security_group.app.id
  description                  = "Database connections to data tier"
  referenced_security_group_id = aws_security_group.data.id
  from_port                    = var.database_port
  ip_protocol                  = "tcp"
  to_port                      = var.database_port
}
