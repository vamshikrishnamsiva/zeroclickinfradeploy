
resource "aws_nat_gateway" "nat_public_1b" {
  availability_mode = "zonal"
  connectivity_type = "public"

  allocation_id = aws_eip.public_1a_eip.id
  subnet_id     = aws_subnet.public_1b.id

  depends_on = [aws_internet_gateway.main]

  tags = {

  }
}
