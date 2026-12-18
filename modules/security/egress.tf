resource "aws_vpc_security_group_egress_rule" "app1ab_outbound" {
  security_group_id = aws_security_group.app1ab-sg.id
  description       = "Allow all Outbound traffic"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"

  tags = {
    Name = "${var.name_prefix}-app-egress-all"
  }
}
