# Route 53 호스팅 영역 데이터 소스
data "aws_route53_zone" "simple_showcase" {
  name = "simple-showcase.shop" # 실습 시에는 보유하고 있는 도메인으로 변경한다.
}

# app.simple-showcase.shop A 레코드
resource "aws_route53_record" "app" {
  zone_id = data.aws_route53_zone.simple_showcase.zone_id
  name    = "app.simple-showcase.shop" # 실습 시에는 보유하고 있는 도메인으로 변경한다.
  type    = "A"

  alias {
    name                   = aws_lb.app.dns_name
    zone_id                = aws_lb.app.zone_id
    evaluate_target_health = true
  }
}

# api.simple-showcase.shop A 레코드
resource "aws_route53_record" "api" {
  zone_id = data.aws_route53_zone.simple_showcase.zone_id
  name    = "api.simple-showcase.shop" # 실습 시에는 보유하고 있는 도메인으로 변경한다.
  type    = "A"

  alias {
    name                   = aws_lb.app.dns_name
    zone_id                = aws_lb.app.zone_id
    evaluate_target_health = true
  }
}
