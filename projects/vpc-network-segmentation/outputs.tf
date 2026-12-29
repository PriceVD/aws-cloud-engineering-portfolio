output "vpc_id" {
  description = "ID of the segmented VPC."
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "IPv4 CIDR range assigned to the VPC."
  value       = aws_vpc.main.cidr_block
}

output "subnet_ids" {
  description = "Subnet IDs grouped by tier and Availability Zone."
  value = {
    for name, subnet in aws_subnet.tier : name => subnet.id
  }
}

output "route_table_ids" {
  description = "Route table IDs for each network tier."
  value = {
    public = aws_route_table.public.id
    app    = aws_route_table.app.id
    data   = aws_route_table.data.id
  }
}

output "security_group_ids" {
  description = "Security group IDs for each network tier."
  value = {
    ingress = aws_security_group.ingress.id
    app     = aws_security_group.app.id
    data    = aws_security_group.data.id
  }
}
