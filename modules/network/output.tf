output "vpc_id" {
  value = aws_vpc.main.id
}

output "subnet_public_1a" {
  value = aws_subnet.public_1a.id

}

output "subnet_public_1b" {
  value = aws_subnet.public_1b.id

}

output "subnet_private_1a" {
  value = aws_subnet.private_1a.id
}

output "subnet_private_1b" {
  value = aws_subnet.private_1b.id
}


output "nat_public_1b_id" {
  value = aws_nat_gateway.nat_public_1b.id
}

output "nat_public_1b_public_ip" {
  value = aws_nat_gateway.nat_public_1b.public_ip
}
