# 타겟 그룹 생성
resource "aws_lb_target_group" "private_server_target_group" {
  name                 = "simple-showcase-target-group"
  port                 = 80
  protocol             = "HTTP"
  vpc_id               = aws_vpc.main.id
  deregistration_delay = 30

  health_check {
    path                = "/"
    healthy_threshold   = 5
    unhealthy_threshold = 2
    timeout             = 5
    interval            = 30
  }

  tags = {
    Name = "simple-showcase-target-group"
  }
}

/*
# 타겟 그룹에 첫 번째 인스턴스 등록
resource "aws_lb_target_group_attachment" "private_server_01_target_group_attachment" {
  target_group_arn = aws_lb_target_group.private_server_target_group.arn
  target_id        = aws_instance.private_server_01.id
}

# 타겟 그룹에 두 번째 인스턴스 등록
resource "aws_lb_target_group_attachment" "private_server_02_target_group_attachment" {
  target_group_arn = aws_lb_target_group.private_server_target_group.arn
  target_id        = aws_instance.private_server_02.id
}
*/

# ALB를 위한 보안 그룹
resource "aws_security_group" "alb" {
  name        = "simple-showcase-alb-sg"
  description = "Security group for ALB"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "simple-showcase-alb-sg"
  }
}

# ALB 보안 그룹 인바운드 규칙 (HTTP)
resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id
  description       = "HTTP from my IP"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
  cidr_ipv4         = "${chomp(data.http.myip.response_body)}/32"
}

# ALB 보안 그룹 아웃바운드 규칙
resource "aws_vpc_security_group_egress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id
  description       = "Allow HTTP outbound traffic"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
  cidr_ipv4         = aws_vpc.main.cidr_block
}

# ALB 생성
resource "aws_lb" "app" {
  name               = "simple-showcase-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = [aws_subnet.public_a_01.id, aws_subnet.public_c_01.id]

  tags = {
    Name = "simple-showcase-alb"
  }
}

# ALB 리스너 생성
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.app.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.private_server_target_group.arn
  }
}
