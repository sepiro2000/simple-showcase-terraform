# Route 53 호스팅 영역 데이터 소스
data "aws_route53_zone" "simple_showcase" {
  name = "simple-showcase.shop" # 실습 시에는 보유하고 있는 도메인으로 변경한다. 
}

# app.simple-showcase.shop A 레코드
resource "aws_route53_record" "app" {
  zone_id = data.aws_route53_zone.simple_showcase.zone_id
  name    = "app.simple-showcase.shop" # 실습 시에는 보유하고 있는 도메인으로 변경한다. 
  type    = "A"
  ttl     = "300"
  records = [aws_eip.server.public_ip]
}

# api.simple-showcase.shop A 레코드
resource "aws_route53_record" "api" {
  zone_id = data.aws_route53_zone.simple_showcase.zone_id
  name    = "api.simple-showcase.shop" # 실습 시에는 보유하고 있는 도메인으로 변경한다. 
  type    = "A"
  ttl     = "300"
  records = [aws_eip.server.public_ip]
}
