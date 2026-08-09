# Create an EC2 key pair for primary AWS provider
resource "aws_key_pair" "key_pair_server_a" {
  provider   = aws.primary
  key_name   = "application_server_Key_pair"
  public_key = file("ssh_key/application_server.pub")

  tags = {
    Name = "application_server_Key_pair"
  }
}