# Create the VPC
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true 
  enable_dns_support   = true 

  tags = {
    Name = "${var.project_name}-vpc"
  }
}

# Create a Public Subnet
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidr
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-public-subnet"
  }
}

# Create an Internet Gateway
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-igw"
  }
}

# Create a Custom Route Table for the Public Subnet
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "${var.project_name}-public-rt"
  }
}

# Associate the Route Table with the Public Subnet
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# Dynamically look up the latest official Ubuntu 22.04 AMI
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Official Canonical Owner ID

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Create a Security Group for the Web Server
resource "aws_security_group" "web_sg" {
  name        = "${var.project_name}-web-sg"
  description = "Allow inbound HTTP traffic"
  vpc_id      = aws_vpc.main.id

  # Inbound Rule: Allow HTTP traffic from anywhere
  ingress {
    description = "HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Outbound Rule: Allow the instance to talk to the internet completely
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1" # Evaluates to all protocols
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-web-sg"
  }
}

# Create the EC2 Instance
resource "aws_instance" "web_server" {
  ami                    = data.aws_ami.ubuntu.id 
  instance_type          = "t3.micro" 
  subnet_id              = aws_subnet.public.id 
  vpc_security_group_ids = [aws_security_group.web_sg.id] 

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required" # Forces IMDSv2 
    http_put_response_hop_limit = 1 
  }

  # Bootstrap script to install Nginx and write a custom landing page
  user_data = <<-EOF
              #!/bin/bash
              sudo apt-get update -y 
              sudo apt-get install nginx -y 
              sudo systemctl start nginx 
              sudo systemctl enable nginx
              
              # Create a professional looking landing page
              echo "<h1>Platform Engineering Portfolio</h1><p>Infrastructure provisioned successfully via Terraform.</p>" | sudo tee /var/www/html/index.html 
              EOF

  tags = {
    Name = "${var.project_name}-web-server" 
  }
}