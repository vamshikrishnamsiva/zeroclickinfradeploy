resource "aws_subnet" "public_1a" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_1a_cidr
  availability_zone       = var.az_use1a
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.name_prefix}-subnet-public-1a"
  }

}

resource "aws_subnet" "public_1b" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_1b_cidr
  availability_zone       = var.az_use1b
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.name_prefix}-subnet-public-1b"
  }

}

resource "aws_subnet" "private_1a" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.private_subnet_1a_cidr
  availability_zone       = var.az_use1a
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.name_prefix}-subnet-private-1a"
  }

}

resource "aws_subnet" "private_1b" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.private_subnet_1b_cidr
  availability_zone       = var.az_use1b
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.name_prefix}-subnet-private-1b"
  }

}
