output "vpc_id" {
  description = "VPC ID."
  value       = aws_vpc.Terraform_vpc.id
}

output "public_subnets" {
  description = "Public subnet IDs."
  value       = aws_subnet.Terraform_public_Sub[*].id
}

output "private_subnets" {
  description = "Private subnet IDs."
  value       = aws_subnet.Terraform_private_sub[*].id
}

output "private_subnets_ids" {
  description = "Private subnet IDs."
  value       = aws_subnet.Terraform_private_sub.*.id
}

output "public_subnet_ids" {
  description = "Public subnet IDs."
  value       = aws_subnet.Terraform_public_Sub.*.id
}

output "vpc_cidr_block" {
  description = "VPC CIDR block."
  value       = aws_vpc.Terraform_vpc.cidr_block
}

output "public_route_table_ids" {
  description = "Public route table IDs."
  value       = [for rtb in aws_route_table.public_route_table : rtb.id]
}

output "private_route_table_ids" {
  description = "Private route table IDs."
  value       = [for rtb in aws_route_table.private_route_table : rtb.id]
}

output "internet_gateway_id" {
  description = "Internet Gateway ID."
  value       = aws_internet_gateway.Terraform_igw.id
}
