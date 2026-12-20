resource "aws_vpc_security_group_egress_rule" "bastion_host_outbound" {
  security_group_id = aws_security_group.bastion_host-sg.id
  description       = "Allow all Outbound traffic"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"

  tags = {
    Name = "${var.name_prefix}-bastion-egress-all"
  }
}

resource "aws_vpc_security_group_egress_rule" "app1ab_outbound" {
  security_group_id = aws_security_group.private_1ab-sg.id
  description       = "Allow all outbound traffic"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"

  tags = {
    Name = "${var.name_prefix}-app1ab-egress-all"
  }
}

# ALB HTTP -> Instance
resource "aws_vpc_security_group_egress_rule" "alb_http" {
  security_group_id            = aws_security_group.alb_sg.id
  referenced_security_group_id = aws_security_group.private_1ab-sg.id

  from_port   = 80
  to_port     = 80
  ip_protocol = "tcp"
}
