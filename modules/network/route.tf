# Public route
resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = local.all_ipv4
  gateway_id             = aws_internet_gateway.main.id
}

resource "aws_route" "private_internet_1a" {
  route_table_id         = aws_route_table.private_1a.id
  destination_cidr_block = local.all_ipv4
  nat_gateway_id         = aws_nat_gateway.nat_public_1b.id
}

resource "aws_route" "private_internet_1b" {
  route_table_id         = aws_route_table.private_1b.id
  destination_cidr_block = local.all_ipv4
  nat_gateway_id         = aws_nat_gateway.nat_public_1b.id
}
