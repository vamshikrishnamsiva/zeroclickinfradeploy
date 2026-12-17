# region - use1 (us-east-1)
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  instance_tenancy     = var.vpc_instance_tenancy
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "${local.name_prefix}-vpc"
  }
}

# public subnet 
resource "aws_subnet" "public_1a" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_1a_cidr
  availability_zone       = var.az_use1a
  map_public_ip_on_launch = true

  tags = {
    Name = "${local.name_prefix}-subnet-public-1a"
  }

}

resource "aws_subnet" "public_1b" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_1b_cidr
  availability_zone       = var.az_use1b
  map_public_ip_on_launch = true

  tags = {
    Name = "${local.name_prefix}-subnet-public-1b"
  }

}

# private subnet
resource "aws_subnet" "private_1a" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.private_subnet_1a_cidr
  availability_zone       = var.az_use1a
  map_public_ip_on_launch = false

  tags = {
    Name = "${local.name_prefix}-subnet-private-1a"
  }

}

resource "aws_subnet" "private_1b" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.private_subnet_1b_cidr
  availability_zone       = var.az_use1b
  map_public_ip_on_launch = false

  tags = {
    Name = "${local.name_prefix}-subnet-private-1b"
  }

}

# Internet Gateway
resource "aws_internet_gateway" "main" {

  vpc_id = aws_vpc.main.id
  tags = {
    Name = "${local.name_prefix}-igw"
  }
}

# public route table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "${local.name_prefix}-rt-public"
  }

}

# private route table
resource "aws_route_table" "private_1a" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "${local.name_prefix}-rt-private-1a"
  }

}

resource "aws_route_table" "private_1b" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "${local.name_prefix}-rt-private-1b"
  }

}

# Public route
resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = local.all_ipv4
  gateway_id             = aws_internet_gateway.main.id
}

resource "aws_route_table_association" "public_1a" {
  subnet_id      = aws_subnet.public_1a.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_1b" {
  subnet_id      = aws_subnet.public_1b.id
  route_table_id = aws_route_table.public.id
}
# private route
resource "aws_route_table_association" "private_1a" {
  subnet_id      = aws_subnet.private_1a.id
  route_table_id = aws_route_table.private_1a.id

}

resource "aws_route_table_association" "private_1b" {
  subnet_id      = aws_subnet.private_1b.id
  route_table_id = aws_route_table.private_1b.id
}
