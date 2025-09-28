
resource "aws_budgets_budget" "simple_showcase_monthly_all_services" {
  name         = "simple-showcase-monthly-all-services"
  budget_type  = "COST"
  limit_amount = "50"
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  # 알림 설정
  notification {
    comparison_operator = "GREATER_THAN"
    threshold           = 30
    threshold_type      = "PERCENTAGE"
    notification_type   = "ACTUAL"

    subscriber_email_addresses = ["your-email@example.com"] # TODO: Please change this to your email address
  }
}

resource "aws_budgets_budget" "simple_showcase_rds_monthly" {
  name         = "simple-showcase-rds-monthly-cost"
  budget_type  = "COST"
  limit_amount = "25"
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  # 비용 필터: "Amazon Relational Database Service" 비용만 집계
  cost_filter {
    name   = "Service"
    values = ["Amazon Relational Database Service"]
  }

  # 알림 설정
  notification {
    comparison_operator = "GREATER_THAN"
    threshold           = 80
    threshold_type      = "PERCENTAGE"
    notification_type   = "ACTUAL"

    subscriber_email_addresses = ["your-email@example.com"] # TODO: Please change this to your email address
  }
}
