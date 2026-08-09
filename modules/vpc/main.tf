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

data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_vpc" "Terraform_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(
    {
      Name = var.name
    },
    var.tags
  )
}

resource "aws_subnet" "Terraform_public_Sub" {
  count             = length(var.public_subnet_cidrs)
  vpc_id            = aws_vpc.Terraform_vpc.id
  cidr_block        = var.public_subnet_cidrs[count.index]
  availability_zone = data.aws_availability_zones.available.names[count.index % length(data.aws_availability_zones.available.names)]

  tags = merge(
    {
      Name = "${var.name}-public-subnet-${count.index + 1}"
    },
    var.tags
  )
}

resource "aws_route_table" "public_route_table" {
  count  = length(var.public_subnet_cidrs)
  vpc_id = aws_vpc.Terraform_vpc.id

  tags = merge(
    {
      Name = "${var.name}-public-route-table-${count.index + 1}"
    },
    var.tags
  )
}

resource "aws_route" "public_route" {
  count                  = length(var.public_subnet_cidrs)
  route_table_id         = aws_route_table.public_route_table[count.index].id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.Terraform_igw.id
}

resource "aws_route_table_association" "public_subnet_assoc" {
  count          = length(var.public_subnet_cidrs)
  subnet_id      = aws_subnet.Terraform_public_Sub[count.index].id
  route_table_id = aws_route_table.public_route_table[count.index].id
}

resource "aws_subnet" "Terraform_private_sub" {
  count             = length(var.private_subnet_cidrs)
  vpc_id            = aws_vpc.Terraform_vpc.id
  cidr_block        = var.private_subnet_cidrs[count.index]
  availability_zone = data.aws_availability_zones.available.names[count.index % length(data.aws_availability_zones.available.names)]

  tags = merge(
    {
      Name = "${var.name}-private-subnet-${count.index + 1}"
    },
    var.tags
  )
}

resource "aws_route_table" "private_route_table" {
  count  = length(var.private_subnet_cidrs)
  vpc_id = aws_vpc.Terraform_vpc.id

  tags = merge(
    {
      Name = "${var.name}-private-route-table-${count.index + 1}"
    },
    var.tags
  )
}

resource "aws_route" "private_nat_route" {
  count                  = var.enable_nat_gateway ? length(var.private_subnet_cidrs) : 0
  route_table_id         = aws_route_table.private_route_table[count.index].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat[0].id
}

resource "aws_route_table_association" "private_subnet_assoc" {
  count          = length(var.private_subnet_cidrs)
  subnet_id      = aws_subnet.Terraform_private_sub[count.index].id
  route_table_id = aws_route_table.private_route_table[count.index].id
}

resource "aws_internet_gateway" "Terraform_igw" {
  vpc_id = aws_vpc.Terraform_vpc.id

  tags = merge(
    {
      Name = "${var.name}-igw"
    },
    var.tags
  )
}

resource "aws_eip" "nat_eip" {
  count  = var.enable_nat_gateway ? 1 : 0
  domain = "vpc"

  tags = merge(
    {
      Name = "${var.name}-nat-eip"
    },
    var.tags
  )
}

resource "aws_nat_gateway" "nat" {
  count         = var.enable_nat_gateway ? 1 : 0
  allocation_id = aws_eip.nat_eip[count.index].id
  subnet_id     = aws_subnet.Terraform_public_Sub[0].id

  tags = merge(
    {
      Name = "${var.name}-nat-gateway"
    },
    var.tags
  )
}

resource "aws_default_security_group" "default" {
  vpc_id = aws_vpc.Terraform_vpc.id

  # Review before production use. This permits all inbound traffic.
  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  lifecycle {
    # Preserve security group rule changes made outside Terraform.
    ignore_changes = [
      ingress,
      egress,
    ]
  }
}
