# 키 페어 생성
resource "aws_key_pair" "key_pair" {
  key_name   = "simple-showcase-key-pair"
  public_key = file("../key_pair/simple-showcase-key-pair.pub")
}

# 내 IP 조회
data "http" "myip" {
  url = "https://checkip.amazonaws.com"
}

# 프라이빗 서브넷의 애플리케이션 서버를 위한 위한 보안 그룹
resource "aws_security_group" "private_server" {
  name        = "simple-showcase-private-server-sg"
  description = "Security group for simple showcase private server"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "simple-showcase-private-server-sg"
  }
}

# EC2 인스턴스에서 배스천 서버로부터의 22번 포트에 대한 인바운드 허용
resource "aws_vpc_security_group_ingress_rule" "ssh_from_bastion" {
  security_group_id = aws_security_group.private_server.id
  description       = "SSH from bastion"
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
  cidr_ipv4         = "${aws_instance.bastion.private_ip}/32"
}

# VPC 내에서의 HTTP 트래픽 허용
resource "aws_vpc_security_group_ingress_rule" "http_from_vpc" {
  security_group_id = aws_security_group.private_server.id
  description       = "HTTP from VPC"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
  cidr_ipv4         = aws_vpc.main.cidr_block
}

# 프라이빗 인스턴스에서 외부로의 HTTP 트래픽 허용
resource "aws_vpc_security_group_egress_rule" "http_from_private" {
  security_group_id = aws_security_group.private_server.id
  description       = "Allow HTTP outbound traffic"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
}

# 프라이빗 인스턴스에서 외부로의 HTTPS 트래픽 허용
resource "aws_vpc_security_group_egress_rule" "https_from_private" {
  security_group_id = aws_security_group.private_server.id
  description       = "Allow HTTPS outbound traffic"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
}

# 프라이빗 인스턴스에서 Aurora MySQL에 대한 아웃바운드 보안 규칙 추가, private_subnet_a로 접근 가능하도록 설정
resource "aws_vpc_security_group_egress_rule" "mysql_from_private_to_private_a" {
  security_group_id = aws_security_group.private_server.id
  description       = "Allow MySQL outbound traffic"
  from_port         = 3306
  to_port           = 3306
  ip_protocol       = "tcp"
  cidr_ipv4         = aws_subnet.private_a_01.cidr_block
}

# 프라이빗 인스턴스에서 Aurora MySQL에 대한 아웃바운드 보안 규칙 추가, private_subnet_c로 접근 가능하도록 설정
resource "aws_vpc_security_group_egress_rule" "mysql_from_private_to_private_c" {
  security_group_id = aws_security_group.private_server.id
  description       = "Allow MySQL outbound traffic"
  from_port         = 3306
  to_port           = 3306
  ip_protocol       = "tcp"
  cidr_ipv4         = aws_subnet.private_c_01.cidr_block
}
