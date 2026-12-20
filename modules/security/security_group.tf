resource "aws_security_group" "bastion_host-sg" {
  name   = "${var.name_prefix}-bastion_host-sg"
  vpc_id = var.vpc_id

  # ## SSH
  # ingress {
  #   description = "Allow ssh from my ip"
  #   from_port   = 22
  #   to_port     = 22
  #   protocol    = "tcp"
  #   cidr_blocks = [var.allowed_ssh_cidr]
  # }

  # # HTTP
  # ingress {
  #   description = "Allow HTTP"
  #   from_port   = 80
  #   to_port     = 80
  #   protocol    = "tcp"
  #   cidr_blocks = ["0.0.0.0/0"]
  # }

  # egress {
  #   description = "Allow all Outbound traffic"
  #   from_port   = 0
  #   to_port     = 0
  #   protocol    = "-1"
  #   cidr_blocks = ["0.0.0.0/0"]
  # }
  tags = {
    Name = "${var.name_prefix}-bastion_host-sg"
  }
}

resource "aws_security_group" "private_1ab-sg" {
  name   = "${var.name_prefix}-private_1ab-sg"
  vpc_id = var.vpc_id

  tags = {
    Name = "${var.name_prefix}-private_1ab-sg"
  }

}

# ALB SG
resource "aws_security_group" "alb_sg" {
  name   = "${var.name_prefix}-alb-sg"
  vpc_id = var.vpc_id

  tags = {
    Name = "${var.name_prefix}-alb-sg"
  }
}
