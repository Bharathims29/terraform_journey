variable "region" {
  description = "AWS region where the VPC and related resources are created."
  type        = string
  default     = "us-east-1"
}

variable "enable_nat_gateway" {
  description = "Whether to provision a NAT Gateway for private subnet outbound internet access."
  type        = bool
  default     = false
}

variable "name" {
  type        = string
  description = "Base name for the VPC and related resources."
}

variable "vpc_cidr" {
  type        = string
  description = "Primary IPv4 CIDR block for the VPC."
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "IPv4 CIDR blocks for public subnets."
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "IPv4 CIDR blocks for private subnets."
}

variable "tags" {
  type        = map(string)
  description = "Additional tags to apply to resources created by this module."
  default     = {}
}

variable "vpc_flow_logs_retention_period" {
  type        = number
  description = "The number of days to retain VPC flow logs in CloudWatch Logs. Set to 0 to retain indefinitely (not recommended for cost)."
  default     = 14
}

variable "enable_vpc_flow_logs" {
  description = "Whether to enable VPC Flow Logs."
  type        = bool
  default     = false
}
