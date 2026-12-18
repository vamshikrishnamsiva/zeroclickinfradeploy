
# resource "aws_instance" "bastion_host-1a" {
#   ami           = var.ec2_instance_ami
#   instance_type = var.ec2_instance_type
#   key_name      = var.key_pair

#   subnet_id                   = var.subnet_public_1a_id
#   vpc_security_group_ids      = [var.bastion_host_sg_id]
#   associate_public_ip_address = true

#   root_block_device {
#     volume_type           = "gp3"
#     volume_size           = var.ec2_instance_volume_size
#     encrypted             = true
#     delete_on_termination = true
#   }

#   tags = {
#     Name = "${var.name_prefix}-bastion_host-1a"
#   }
# }

resource "aws_instance" "app1a" {
  ami           = var.ec2_instance_ami
  instance_type = var.ec2_instance_type
  key_name      = var.key_pair

  subnet_id                   = var.subnet_private_1a_id
  vpc_security_group_ids      = [var.private_1ab-sg_id]
  associate_public_ip_address = false

  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.ec2_instance_volume_size
    encrypted             = true
    delete_on_termination = true

    tags = {
      Name = "${var.name_prefix}-app1a-ebs"
    }
  }
  tags = {
    Name = "${var.name_prefix}-app1a"
  }
}

resource "aws_instance" "app1b" {
  ami           = var.ec2_instance_ami
  instance_type = var.ec2_instance_type
  key_name      = var.key_pair

  subnet_id                   = var.subnet_private_1b_id
  vpc_security_group_ids      = [var.private_1ab-sg_id]
  associate_public_ip_address = false

  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.ec2_instance_volume_size
    encrypted             = true
    delete_on_termination = true

    tags = {
      Name = "${var.name_prefix}-app1b-ebs"
    }
  }
  tags = {
    Name = "${var.name_prefix}-app1b"
  }
}
