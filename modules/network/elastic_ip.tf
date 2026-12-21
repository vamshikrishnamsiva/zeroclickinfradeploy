resource "aws_eip" "public_1a_eip" {
  domain = "vpc"

  tags = {
    Name = "${var.name_prefix}-eip-nat-1ab"
  }
}
