
# public route table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "${var.name_prefix}-rt-public"
  }

}

# private route table 1a
resource "aws_route_table" "private_1a" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "${var.name_prefix}-rt-private-1a"
  }

}

# private route table 1b
resource "aws_route_table" "private_1b" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "${var.name_prefix}-rt-private-1b"
  }

}
