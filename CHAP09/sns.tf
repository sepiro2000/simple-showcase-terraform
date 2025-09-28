# 1. 알림을 발행할 SNS 토픽 생성
resource "aws_sns_topic" "alarms" {
  name = "simple-showcase-alarms-topic"
}

# 2. 위에서 만든 SNS 토픽에 이메일 주소 구독
resource "aws_sns_topic_subscription" "email_alerts" {
  topic_arn = aws_sns_topic.alarms.arn
  protocol  = "email"
  endpoint  = "your-email@example.com" # TODO: Please change this to your email address
}
