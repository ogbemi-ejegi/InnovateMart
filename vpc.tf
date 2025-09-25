# Define the AWS provider and region
provider "aws" {
  region = "eu-west-2" 
}

# Create the VPC
resource "aws_vpc" "innovatemart_vpc" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "InnovateMart-VPC"
  }
}

# Create two public subnets in different Availability Zones for high availability
resource "aws_subnet" "public_subnet_1" {
  vpc_id                  = aws_vpc.innovatemart_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "eu-west-2a"
  map_public_ip_on_launch = true # Nodes get public IPs
  tags = {
    Name = "InnovateMart-Public-Subnet-1"
  }
}

resource "aws_subnet" "public_subnet_2" {
  vpc_id                  = aws_vpc.innovatemart_vpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "eu-west-2b"
  map_public_ip_on_launch = true # Nodes get public IPs
  tags = {
    Name = "InnovateMart-Public-Subnet-2"
  }
}

# Create an Internet Gateway to allow traffic to the internet
resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.innovatemart_vpc.id
  tags = {
    Name = "InnovateMart-IGW"
  }
}

# Create a route table to route traffic through the IGW
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.innovatemart_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }

  tags = {
    Name = "InnovateMart-Public-RT"
  }
}

# Associate the route table with our subnets
resource "aws_route_table_association" "a" {
  subnet_id      = aws_subnet.public_subnet_1.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "b" {
  subnet_id      = aws_subnet.public_subnet_2.id
  route_table_id = aws_route_table.public_rt.id
}