output "bastion_host-sg" {
  value = aws_security_group.bastion_host-sg.id
}

output "private_1ab-sg" {
  value = aws_security_group.private_1ab-sg.id
}
