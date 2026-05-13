#####
##### --- VPC och nätverk ---
#####

resource "aws_vpc" "cloudfront-vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "cloudfront-vpc" }
}

#
# --- Publika subnät ---
#

resource "aws_subnet" "public_a" {
  vpc_id                  = aws_vpc.cloudfront-vpc.id
  cidr_block              = "10.0.10.0/24"
  availability_zone       = "eu-north-1a"

  tags = { Name = "public-subnet-a" }
}

resource "aws_subnet" "public_b" {
  vpc_id                  = aws_vpc.cloudfront-vpc.id
  cidr_block              = "10.0.11.0/24"
  availability_zone       = "eu-north-1b"

  tags = { Name = "public-subnet-b" }
}

#
# --- Privata subnät (backend) ---
#

resource "aws_subnet" "private_app_a" {
  vpc_id            = aws_vpc.cloudfront-vpc.id
  cidr_block        = "10.0.20.0/24"
  availability_zone = "eu-north-1a"

  tags = { Name = "private-app-subnet-a" }
}

resource "aws_subnet" "private_app_b" {
  vpc_id            = aws_vpc.cloudfront-vpc.id
  cidr_block        = "10.0.21.0/24"
  availability_zone = "eu-north-1b"

  tags = { Name = "private-app-subnet-b" }
}

#
# --- Privata subnät (databas) ---
#

resource "aws_subnet" "private_db_a" {
  vpc_id            = aws_vpc.cloudfront-vpc.id
  cidr_block        = "10.0.30.0/24"
  availability_zone = "eu-north-1a"

  tags = { Name = "private-db-subnet-a" }
}

resource "aws_subnet" "private_db_b" {
  vpc_id            = aws_vpc.cloudfront-vpc.id
  cidr_block        = "10.0.31.0/24"
  availability_zone = "eu-north-1b"

  tags = { Name = "private-db-subnet-b" }
}

#
# --- Internet Gateway ---
#

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.cloudfront-vpc.id

  tags = { Name = "main-igw" }
}

#
# --- Elastic IPs för NAT ---
#

resource "aws_eip" "nat_a" {
  domain = "vpc"
  tags = { Name = "nat-eip-a" }
}

resource "aws_eip" "nat_b" {
  domain = "vpc"
  tags = { Name = "nat-eip-b" }
}

#
# --- NAT Gateways ---
#

resource "aws_nat_gateway" "nat_a" {
  allocation_id = aws_eip.nat_a.id
  subnet_id     = aws_subnet.public_a.id
  tags = { Name = "nat-a" }
}

resource "aws_nat_gateway" "nat_b" {
  allocation_id = aws_eip.nat_b.id
  subnet_id     = aws_subnet.public_b.id
  tags = { Name = "nat-b" }
}

#
# --- Route table: publika subnät ---
#

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.cloudfront-vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = { Name = "rt-public" }
}

resource "aws_route_table_association" "public_a" {
  subnet_id      = aws_subnet.public_a.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_b" {
  subnet_id      = aws_subnet.public_b.id
  route_table_id = aws_route_table.public.id
}

#
# --- Route tables: private app-subnät ---
#

resource "aws_route_table" "private_app_a" {
  vpc_id = aws_vpc.cloudfront-vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat_a.id
  }

  tags = { Name = "rt-private-app-a" }
}

resource "aws_route_table_association" "private_app_a" {
  subnet_id      = aws_subnet.private_app_a.id
  route_table_id = aws_route_table.private_app_a.id
}

resource "aws_route_table" "private_app_b" {
  vpc_id = aws_vpc.cloudfront-vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat_b.id
  }

  tags = { Name = "rt-private-app-b" }
}

resource "aws_route_table_association" "private_app_b" {
  subnet_id      = aws_subnet.private_app_b.id
  route_table_id = aws_route_table.private_app_b.id
}

#
# --- Route tables: private databas-subnät ---
#

resource "aws_route_table" "private_db" {
  vpc_id = aws_vpc.cloudfront-vpc.id

  tags = { Name = "rt-private-db" }
}

resource "aws_route_table_association" "private_db_a" {
  subnet_id      = aws_subnet.private_db_a.id
  route_table_id = aws_route_table.private_db.id
}

resource "aws_route_table_association" "private_db_b" {
  subnet_id      = aws_subnet.private_db_b.id
  route_table_id = aws_route_table.private_db.id
}