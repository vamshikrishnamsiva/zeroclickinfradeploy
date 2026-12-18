output "bastion_public_ip" {
  value = aws_instance.bastion_host-1a.public_ip
}

output "app1a_private_ip" {
  value = aws_instance.app1a.private_ip
}

output "app1b_private_ip" {
  value = aws_instance.app1b.private_ip
}
