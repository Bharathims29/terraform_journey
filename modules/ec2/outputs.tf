output "instance_ids" {
  description = "EC2 instance ID."
  value       = aws_instance.ec2_instance.id
}

output "public_ip" {
  description = "The public IP address assigned to the EC2 instance. This will be null if 'associate_public_ip_address' is false and 'elastic_ip_address' is false."
  value       = aws_instance.ec2_instance.public_ip
}

output "public_dns" {
  description = "The public DNS name of the EC2 instance."
  value       = aws_instance.ec2_instance.public_dns
}
