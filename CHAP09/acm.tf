# CF 배포를 위한 ACM 인증서
data "aws_acm_certificate" "certificate_for_cf" {
  provider = aws.us-east-1
  domain   = "*.simple-showcase.shop"
  statuses = ["ISSUED"]
}

# ALB 배포를 위한 ACM 인증서    
data "aws_acm_certificate" "certificate_for_alb" {
  domain   = "*.simple-showcase.shop"
  statuses = ["ISSUED"]
}
