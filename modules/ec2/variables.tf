variable "region" {
  description = "AWS region where the EC2 instance and related resources are deployed."
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "Custom AMI ID. If provided, this overrides ami_type lookup."
  type        = string
  default     = null
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t2.micro"
}

variable "subnet_id" {
  description = "VPC subnet ID where the EC2 instance is launched."
  type        = string
}

variable "associate_public_ip_address" {
  description = "Whether to assign a public IP address to the EC2 instance."
  type        = bool
  default     = true
}

variable "elastic_ip_address" {
  description = "Whether to allocate and associate an Elastic IP with the EC2 instance."
  type        = bool
  default     = false
}

variable "key_name" {
  description = "EC2 key pair name for SSH access."
  type        = string
}

variable "iam_profile" {
  description = "IAM instance profile name or ARN to attach to the EC2 instance."
  type        = string
}

variable "volume_size" {
  description = "Root EBS volume size in GiB."
  type        = number
  default     = 8
}

variable "volume_type" {
  description = "Root EBS volume type."
  type        = string
  default     = "gp3"
}

variable "name" {
  description = "Base name for the EC2 instance and related resources."
  type        = string
}

variable "tags" {
  description = "Additional tags to apply to resources created by this module."
  type        = map(string)
  default     = {}
}

variable "vpc_id" {
  description = "VPC ID where the EC2 instance and security group are created."
  type        = string
}

variable "sg_ingress_rules" {
  description = "Ingress security group rules for the EC2 instance."
  type = list(object({
    from_port   = number
    to_port     = number
    protocol    = string
    cidr_blocks = list(string)
    description = string
  }))
}

variable "sg_egress_rules" {
  description = "Egress security group rules for the EC2 instance."
  type = list(object({
    from_port   = number
    to_port     = number
    protocol    = string
    cidr_blocks = list(string)
    description = string
  }))
}

variable "ami_type" {
  description = "AMI type to look up when ami_id is not provided."
  type        = string
  default     = "amazon_linux"

  validation {
    condition = contains(
      ["ubuntu_22", "ubuntu_24", "amazon_linux"],
      var.ami_type
    )
    error_message = "ami_type must be ubuntu_22, ubuntu_24, or amazon_linux"
  }
}

variable "user_data" {
  description = "User data script to run when the instance launches."
  type        = string
  default     = null
}
