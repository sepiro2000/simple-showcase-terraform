# 수집할 로그 그룹들을 미리 생성
resource "aws_cloudwatch_log_group" "nginx_access" {
  name              = "/simple-showcase/nginx/access.log"
  retention_in_days = 7 # 로그 보관 기간 (일)
}

resource "aws_cloudwatch_log_group" "nginx_error" {
  name              = "/simple-showcase/nginx/error.log"
  retention_in_days = 7
}

# EC2가 CloudWatch에 로그를 쓸 수 있도록 허용하는 IAM 역할
resource "aws_iam_role" "ec2_cloudwatch_agent" {
  name = "simple-showcase-ec2-cloudwatch-agent-role"

  # EC2 서비스가 이 역할을 맡을(assume) 수 있도록 허용하는 정책
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = "sts:AssumeRole",
        Effect = "Allow",
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

# AWS가 관리하는 CloudWatch Agent 정책을 위에서 만든 역할에 연결
resource "aws_iam_role_policy_attachment" "ec2_cloudwatch_agent" {
  role       = aws_iam_role.ec2_cloudwatch_agent.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy" # ○1
}

# 생성한 IAM 역할을 EC2 인스턴스에 연결하기 위한 인스턴스 프로파일
resource "aws_iam_instance_profile" "ec2_cloudwatch_agent" { # ○2
  name = "simple-showcase-ec2-cloudwatch-agent-profile"
  role = aws_iam_role.ec2_cloudwatch_agent.name
}

resource "aws_cloudwatch_dashboard" "simple_showcase_dashboard" {
  dashboard_name = "simple-showcase-service-dashboard"

  dashboard_body = jsonencode({
    widgets = [
      {
        # 첫 번째 위젯: 오토 스케일링 그룹의 CPU 사용률 
        "type" : "metric",
        "x" : 0,
        "y" : 0,
        "width" : 12,
        "height" : 6,
        "properties" : {
          "metrics" : [
            ["AWS/EC2", "CPUUtilization", "AutoScalingGroupName", "simple-showcase-private-server-autoscaling-group"],
            ["...", { "stat" : "Minimum" }],
            ["...", { "stat" : "Average" }]
          ],
          "view" : "timeSeries",
          "stacked" : false,
          "region" : "ap-northeast-2",
          "stat" : "Maximum",
          "period" : 60,
          "title" : "Auto Scaling Group CPUUtilization"
        }
      },
      {
        # 두 번째 위젯: 데이터베이스의 CPU 사용률 
        "type" : "metric",
        "x" : 12,
        "y" : 0,
        "width" : 12,
        "height" : 6,
        "properties" : {
          "metrics" : [
            ["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", "simple-showcase-aurora-mysql-instance-1", { "period" : 60 }]
          ]
          "view" : "timeSeries",
          "stacked" : false,
          "region" : "ap-northeast-2",
          "stat" : "Average",
          "period" : 60,
          "title" : "Aurora MySQL CPUUtilization",
        }
      },
      {
        # 세 번째 위젯: ALB 요청 수
        "type" : "metric",
        "x" : 0,
        "y" : 6,
        "width" : 12,
        "height" : 6,
        "properties" : {
          "metrics" : [
            ["AWS/ApplicationELB", "RequestCount", "LoadBalancer", aws_lb.app.arn_suffix, { "stat" = "Sum" }]
          ]
          "view" : "timeSeries",
          "period" : 60,
          "stacked" : false,
          "region" : "ap-northeast-2",
          "title" : "ALB Request Count (Sum)"
        }
      },
      {
        # 네 번째 위젯: ElastiCache 캐시 Hit/Miss
        "type" : "metric",
        "x" : 12,
        "y" : 6,
        "width" : 12,
        "height" : 6,
        "properties" : {
          "metrics" : [
            ["AWS/ElastiCache", "CacheHits", "CacheClusterId", aws_elasticache_cluster.elasticache_cluster.id],
            [".", "CacheMisses", ".", "."] # 이전 메트릭과 동일한 네임스페이스 및 차원을 사용
          ]
          "view" : "timeSeries",
          "period" : 60,
          "stacked" : false,
          "region" : "ap-northeast-2",
          "title" : "ElastiCache Hits & Misses",
          "stat" : "Sum"
        }
      }
    ]
  })
}
