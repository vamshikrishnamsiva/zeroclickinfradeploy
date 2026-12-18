resource "aws_security_group" "app1ab-sg" {
  name   = "${var.name_prefix}-app-sg"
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
    Name = "${var.name_prefix}-app-sg"
  }
}
