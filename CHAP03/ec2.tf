# 키 페어 생성
resource "aws_key_pair" "key_pair" {
  key_name   = "simple-showcase-key-pair"
  public_key = file("../key_pair/simple-showcase-key-pair.pub")
}

# EC2 인스턴스 생성
resource "aws_instance" "public_server" {
  ami           = "ami-0e967ff96936c0c0c"
  instance_type = "t3.small"
  subnet_id     = aws_subnet.public_a_01.id
  key_name      = aws_key_pair.key_pair.key_name

  vpc_security_group_ids = [aws_security_group.server.id]

  associate_public_ip_address = true

  tags = {
    Name = "simple-showcase-public-server"
  }
}

# 내 IP 조회
data "http" "myip" {
  url = "https://checkip.amazonaws.com"
}

# 보안 그룹 생성
resource "aws_security_group" "server" {
  name        = "simple-showcase-server-sg"
  description = "Security group for simple showcase server"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "simple-showcase-server-sg"
  }
}

# SSH에 대한 인바운드 보안 규칙 추가
resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.server.id
  description       = "SSH from my IP"
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
  cidr_ipv4         = "${chomp(data.http.myip.response_body)}/32"
}

# HTTP에 대한 인바운드 보안 규칙 추가
resource "aws_vpc_security_group_ingress_rule" "http" {
  security_group_id = aws_security_group.server.id
  description       = "HTTP from my IP"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
  cidr_ipv4         = "${chomp(data.http.myip.response_body)}/32"
}

# HTTPS에 대한 아웃바운드 보안 규칙 추가
resource "aws_vpc_security_group_egress_rule" "https" {
  security_group_id = aws_security_group.server.id
  description       = "Allow HTTPS outbound traffic"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
}

# HTTP에 대한 아웃바운드 보안 규칙 추가
resource "aws_vpc_security_group_egress_rule" "http" {
  security_group_id = aws_security_group.server.id
  description       = "Allow HTTP outbound traffic"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
}

# Aurora MySQL에 대한 아웃바운드 보안 규칙 추가, private_subnet_a로 접근 가능하도록 설정
resource "aws_vpc_security_group_egress_rule" "mysql_private_a" {
  security_group_id = aws_security_group.server.id
  description       = "Allow MySQL outbound traffic"
  from_port         = 3306
  to_port           = 3306
  ip_protocol       = "tcp"
  cidr_ipv4         = aws_subnet.private_a_01.cidr_block
}

# Aurora MySQL에 대한 아웃바운드 보안 규칙 추가, private_subnet_c로 접근 가능하도록 설정
resource "aws_vpc_security_group_egress_rule" "mysql_private_c" {
  security_group_id = aws_security_group.server.id
  description       = "Allow MySQL outbound traffic"
  from_port         = 3306
  to_port           = 3306
  ip_protocol       = "tcp"
  cidr_ipv4         = aws_subnet.private_c_01.cidr_block
}


# 공인 IP 주소 할당
resource "aws_eip" "server" {
  domain = "vpc"

  tags = {
    Name = "simple-showcase-public-ip"
  }
}

# Elastic IP를 EC2 인스턴스에 연결
resource "aws_eip_association" "public_server" {
  instance_id   = aws_instance.public_server.id
  allocation_id = aws_eip.server.id
}
