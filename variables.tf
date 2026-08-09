
variable "primary_region" {
  description = "Primary AWS region for resource deployment."
  type        = string
  default     = "us-east-1"
}

variable "secondary_region" {
  description = "Secondary AWS region for disaster recovery or high availability."
  type        = string
  default     = "ap-south-1"
}

variable "ec2_instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t2.micro"
}

variable "assets_bucket_name" {
  description = "S3 bucket name for public assets."
  type        = string
}

variable "private_assets_bucket_name" {
  description = "S3 bucket name for private assets."
  type        = string
}
