module "vpc" {
  source = "./modules/vpc"

  vpc_cidr                       = "10.0.0.0/16"
  public_subnet_cidrs            = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnet_cidrs           = ["10.0.3.0/24", "10.0.4.0/24", "10.0.5.0/24"]
  name                           = "bharathims-vpc"
  enable_nat_gateway             = false
  enable_vpc_flow_logs           = false
  vpc_flow_logs_retention_period = 14
  region                         = var.primary_region

  tags = {
    Environment = "test"
    Project     = "bharathims-vpc"
  }
}

output "vpc_id" {
  description = "VPC ID."
  value       = module.vpc.vpc_id
}

output "public_route_table_ids" {
  description = "Public route table IDs."
  value       = module.vpc.public_route_table_ids
}

output "vpc_cidr_block" {
  description = "VPC CIDR block."
  value       = module.vpc.vpc_cidr_block
}
