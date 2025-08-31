# VPC Setup
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = { Name = "farming-bv-vpc" }
}

# Internet Gateway (for public subnet internet access)
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
  tags = { Name = "farming-bv-igw" }
}

# Public Subnet 1
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true
  tags = { Name = "farming-bv-public-subnet-a" }
}


# Route Table for Public Subnets
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  tags = { Name = "farming-bv-public-rt" }
}

# Route to Internet Gateway for Public Subnets
resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id
}

# Public Subnet 1 Route Table Association
resource "aws_route_table_association" "public_assoc_a" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}


# Data source for Availability Zones
data "aws_availability_zones" "available" {}
