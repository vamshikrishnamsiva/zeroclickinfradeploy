
resource "aws_lb" "main" {

  name               = "${var.name_prefix}-alb"
  internal           = false
  load_balancer_type = "application"
  ip_address_type    = "ipv4"

  security_groups = [
    var.alb_sg_id
  ]

  subnets = [
    var.subnet_public_1a_id,
    var.subnet_public_1b_id
  ]

  # Allow terraform to delete
  enable_deletion_protection = false

  # Controls whether the ALB removes HTTP headers with invalid header names before forwarding requests to backend EC2 instances.
  drop_invalid_header_fields = true

  tags = {
    Name = "${var.name_prefix}-alb"
  }
}

resource "aws_lb_target_group" "app_tg" {
  name     = "${var.name_prefix}-alb-tg-app"
  port     = 80
  protocol = "HTTP"

  # How backend resources are registered - instance/ip/lambda/alb(NLB-ALB)
  target_type = "instance"
  vpc_id      = var.vpc_id

  # Defines how long the load balancer allows existing requests to complete when a target is deregistered.
  deregistration_delay = 30

  # Determines how the ALB distributes requests among healthy targets (round_robin, least_outstanding_requests, weighted_random)
  load_balancing_algorithm_type = "round_robin"

  # Advance Health Checks!!!
  health_check {
    enabled  = true
    protocol = "HTTP"
    # Uses the port on which the target receives application traffic.
    port = "traffic-port"
    path = "/health"
    # Status CODE
    matcher = "200"
    # The approximate time between health checks.
    interval = 30
    # The maximum time AWS waits for a health check response before considering that check unsuccessful.
    timeout = 5
    # The maximum time AWS waits for a health check response before considering that check unsuccessful.
    healthy_threshold = 2
    # A healthy target must fail two consecutive health checks before being marked unhealthy.
    unhealthy_threshold = 2
  }

  tags = {
    Name = "${var.name_prefix}-alb-app-tg"
  }

}

resource "aws_lb_listener" "alb_list_http" {
  load_balancer_arn = aws_lb.main.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app_tg.arn
  }

  tags = {
    Name = "${var.name_prefix}-listner-http"
  }
}

resource "aws_lb_target_group_attachment" "tg_app_1a" {
  target_group_arn = aws_lb_target_group.app_tg.arn
  target_id        = aws_instance.app1a.id
  port             = 80
}

resource "aws_lb_target_group_attachment" "tg_app_1b" {
  target_group_arn = aws_lb_target_group.app_tg.arn
  target_id        = aws_instance.app1b.id
  port             = 80
}
