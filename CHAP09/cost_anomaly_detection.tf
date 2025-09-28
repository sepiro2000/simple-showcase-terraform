resource "aws_ce_anomaly_monitor" "monitor" {
  name              = "simple-showcase-cost-anomaly-monitor"
  monitor_type      = "DIMENSIONAL"
  monitor_dimension = "SERVICE"
}

resource "aws_ce_anomaly_subscription" "email_alerts" {
  name      = "simple-showcase-cost-anomaly-subscription"
  frequency = "IMMEDIATE"

  # 위에서 생성한 모니터의 ARN을 참조하여 연결
  monitor_arn_list = [aws_ce_anomaly_monitor.service_monitor.arn]

  # 알림을 받을 대상으로 SNS 토픽 지정
  subscriber {
    type    = "SNS"
    address = aws_sns_topic.alarms.arn # 8장에서 생성한 SNS 토픽 ARN
  }
}
