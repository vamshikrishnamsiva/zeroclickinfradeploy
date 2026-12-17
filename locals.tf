locals {
  name_prefix = "${var.project}-${var.environment}-${var.aws_region_code}"
  all_ipv4    = "0.0.0.0/0"
  all_ipv6    = "::/0"
}
