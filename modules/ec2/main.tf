terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

data "aws_ami" "ami_id" {
  most_recent = true

  owners = [
    var.ami_type == "ubuntu_22" ? "099720109477" :
    var.ami_type == "ubuntu_24" ? "099720109477" :
    var.ami_type == "amazon_linux" ? "137112412989" :
    "137112412989"
  ]

  filter {
    name = "name"
    values = [
      var.ami_type == "ubuntu_22" ? "ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*" :
      var.ami_type == "ubuntu_24" ? "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*" :
      var.ami_type == "amazon_linux" ? "al2023-ami-2023.*-kernel-6.1-x86_64" :
      "al2023-ami-2023.5.*-kernel-6.1-x86_64"
    ]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

resource "aws_security_group" "security_groups" {
  name        = "${var.name}-sg"
  description = "Security Group for ${var.name}"
  vpc_id      = var.vpc_id

  dynamic "ingress" {
    for_each = var.sg_ingress_rules
    content {
      from_port   = ingress.value.from_port
      to_port     = ingress.value.to_port
      protocol    = ingress.value.protocol
      cidr_blocks = ingress.value.cidr_blocks
      description = ingress.value.description
    }
  }

  dynamic "egress" {
    for_each = var.sg_egress_rules
    content {
      from_port   = egress.value.from_port
      to_port     = egress.value.to_port
      protocol    = egress.value.protocol
      cidr_blocks = egress.value.cidr_blocks
      description = egress.value.description
    }
  }

  tags = merge(
    {
      Name = var.name
    },
    var.tags
  )
}

resource "aws_instance" "ec2_instance" {
  ami                         = var.ami_id != null ? var.ami_id : data.aws_ami.ami_id.id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  associate_public_ip_address = var.associate_public_ip_address
  key_name                    = var.key_name
  iam_instance_profile        = var.iam_profile
  ebs_optimized               = true
  tags                        = var.tags
  monitoring                  = true
  user_data                   = var.user_data

  vpc_security_group_ids = [aws_security_group.security_groups.id]

  root_block_device {
    volume_size = var.volume_size
    volume_type = var.volume_type
  }

  metadata_options {
    # Require IMDSv2 for instance metadata access.
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    http_endpoint               = "enabled"
  }

  lifecycle {
    # Avoid replacing the instance when the selected AMI changes after creation.
    ignore_changes = [
      ami
    ]
  }
}

resource "aws_eip" "instance_eip" {
  count    = var.elastic_ip_address ? 1 : 0
  instance = aws_instance.ec2_instance.id
  domain   = "vpc"

  tags = merge(
    {
      Name = "${var.name}-eip"
    },
    var.tags
  )
}
