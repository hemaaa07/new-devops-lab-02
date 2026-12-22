
# Configure AWS provider
provider "aws" {
region = "us-east-2"
}

# Get the latest Amazon Windows 2022 AMI
data "aws_ami" "windows" {
most_recent = true
owners = ["amazon"]

filter {
name = "name"
values = ["Windows_Server-2022-English-Full-Base-*"]
}

filter {
name = "virtualization-type"
values = ["hvm"]
}
filter {
  name = "architecture"
  values = ["x86_64"]
}
}

# Create Windows EC2 instance
resource "aws_instance" "windows_vm" {
ami = data.aws_ami.windows.id
instance_type = "t3.micro"
key_name = aws_key_pair.windows_key_pair.key_name
tags = {
Name = "Terraform-Windows-Vm"
}
}

# Display public IP
output "ec2_public_ip" {
value = aws_instance.windows_vm.id
}

# Display instance ID
output "instance_id" {
value = aws_instance.windows_vm.id
}

#Display Public ID
output "public_ip" {
    value = aws_instance.windows_vm.public_ip
}


# Generate a private key
resource "tls_private_key" "windows_key" {
algorithm = "RSA"
rsa_bits = 4096
}

# Create AWS EC2 Key Pair
resource "aws_key_pair" "windows_key_pair" {
key_name = "terraform-windows-key"
public_key = tls_private_key.windows_key.public_key_openssh
}

# Save private key locally
resource "local_file" "private_key" {
content = tls_private_key.windows_key.private_key_pem
filename = "${path.module}/terraform-windows-key.pem"
file_permission = "0400"
}

terraform {
required_providers {
aws = {
source = "hashicorp/aws"
}
tls = {
source = "hashicorp/tls"
}
local = {
source = "hashicorp/local"
}
}
}