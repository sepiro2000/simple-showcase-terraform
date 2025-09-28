# 런치 템플릿
resource "aws_launch_template" "simple_showcase_private_server" {
  name          = "simple-showcase-private-server-launch-template"
  image_id      = "ami-03a5647de89f80136"
  instance_type = "t3.small"
  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_cloudwatch_agent.name
  }

  user_data = filebase64("${path.module}/user-data.sh")

  vpc_security_group_ids = [aws_security_group.private_server.id]
}

# 오토 스케일링 그룹
resource "aws_autoscaling_group" "simple_showcase_private_server_asg" {
  name              = "simple-showcase-private-server-autoscaling-group"
  desired_capacity  = 2
  max_size          = 4
  min_size          = 2
  target_group_arns = [aws_lb_target_group.private_server_target_group.arn]
  vpc_zone_identifier = [
    aws_subnet.app_private_a_01.id,
    aws_subnet.app_private_c_01.id
  ]
  health_check_type         = "ELB"
  health_check_grace_period = 60

  launch_template {
    id      = aws_launch_template.simple_showcase_private_server.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "simple-showcase-private-server"
    propagate_at_launch = true
  }
}


# 1. 스케일 아웃(Scale-out) 정책 정의
resource "aws_autoscaling_policy" "scale_out" {
  name                   = "simple-showcase-scale-out-policy"
  autoscaling_group_name = aws_autoscaling_group.simple_showcase_private_server_asg.name
  policy_type            = "SimpleScaling"
  adjustment_type        = "ChangeInCapacity"
  scaling_adjustment     = 1
  cooldown               = 180
}

# 2. 스케일 아웃을 위한 CloudWatch 경보 정의
resource "aws_cloudwatch_metric_alarm" "cpu_10_high" {
  alarm_name          = "simple-showcase-cpu-10-high-alarm"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Average"
  threshold           = 10

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.simple_showcase_private_server_asg.name
  }

  alarm_actions = [
    aws_autoscaling_policy.scale_out.arn,
    aws_autoscaling_policy.scale_in.arn,
    aws_sns_topic.alarms.arn
  ]
}

# 3. 스케일 인(Scale-in) 정책 정의
resource "aws_autoscaling_policy" "scale_in" {
  name                   = "simple-showcase-scale-in-policy"
  autoscaling_group_name = aws_autoscaling_group.simple_showcase_private_server_asg.name
  policy_type            = "SimpleScaling"
  adjustment_type        = "ChangeInCapacity"
  scaling_adjustment     = -1
  cooldown               = 180
}

# 4. 스케일 인을 위한 CloudWatch 경보 정의
resource "aws_cloudwatch_metric_alarm" "cpu_5_low" {
  alarm_name          = "simple-showcase-cpu-5-low-alarm"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 1
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Average"
  threshold           = 5

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.simple_showcase_private_server_asg.name
  }

  alarm_actions = [
    aws_autoscaling_policy.scale_in.arn,
    aws_autoscaling_policy.scale_out.arn,
    aws_sns_topic.alarms.arn
  ]
}
