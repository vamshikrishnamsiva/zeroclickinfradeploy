resource "aws_vpc_security_group_ingress_rule" "allow_ssh" {

  security_group_id = aws_security_group.bastion_host-sg.id
  description       = "Allow SSH from IP"
  cidr_ipv4         = var.allowed_ssh_cidr
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"

  tags = {
    Name = "${var.name_prefix}-bastion-ingress-ssh"
  }
}

resource "aws_vpc_security_group_ingress_rule" "app_icmp" {
  description                  = "Allow ping from bastion host"
  security_group_id            = aws_security_group.private_1ab-sg.id
  referenced_security_group_id = aws_security_group.bastion_host-sg.id
  ip_protocol                  = "icmp"
  from_port                    = 8
  to_port                      = 0
}

resource "aws_vpc_security_group_ingress_rule" "App_ssh" {
  security_group_id            = aws_security_group.private_1ab-sg.id
  referenced_security_group_id = aws_security_group.bastion_host-sg.id
  description                  = "Allow SSH From Bastion Host"
  from_port                    = 22
  to_port                      = 22
  ip_protocol                  = "tcp"

  tags = {
    Name = "${var.name_prefix}-app-ingress-ssh"
  }
}


# ALB INGRESS
resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb_sg.id
  description       = "Allow HTTP from Internet"

  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 80
  to_port     = 80
  ip_protocol = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "private_http_alb" {
  security_group_id            = aws_security_group.private_1ab-sg.id
  referenced_security_group_id = aws_security_group.alb_sg.id

  from_port   = 80
  to_port     = 80
  ip_protocol = "tcp"
}
