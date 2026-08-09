module "ec2_instance" {
  source = "./modules/ec2"
  region = var.primary_region

  ami_type                    = "amazon_linux"
  instance_type               = var.ec2_instance_type
  subnet_id                   = module.vpc.private_subnets_ids[0]
  associate_public_ip_address = false
  key_name                    = aws_key_pair.key_pair_server_a.key_name
  volume_size                 = 10
  volume_type                 = "gp3"
  name                        = "application_server"
  iam_profile                 = module.ssm_iam_role.profile_name

  tags = {
    Environment = "production"
    Project     = "Bharathi_MS"
    Name        = "Application_server"
    ansible     = "yes"
  }

  vpc_id = module.vpc.vpc_id

  sg_ingress_rules = [
    {
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = ["192.168.0.0/16"]
      description = "Allow HTTP traffic within VPC"
    },
    {
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = ["192.168.0.0/16"]
      description = "Allow HTTPS traffic within VPC"
    },
    {
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = ["192.168.0.0/16", "10.0.0.0/16"]
      description = "Allow SSH access within VPC and additional network"
    }
  ]

  sg_egress_rules = [
    {
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = ["0.0.0.0/0"]
      description = "Allow all outbound traffic"
    }
  ]
}

output "ec2_instance_public_ip" {
  description = "The public IP address of Application Server A (will be empty if no public IP is assigned)."
  value       = module.ec2_instance.public_ip
}

output "ec2_instance_id_a" {
  value = module.ec2_instance.instance_ids
}
