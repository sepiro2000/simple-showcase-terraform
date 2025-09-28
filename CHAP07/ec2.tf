# 키 페어 생성
resource "aws_key_pair" "key_pair" {
  key_name   = "simple-showcase-key-pair"
  public_key = file("../key_pair/simple-showcase-key-pair.pub")
}

/*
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
*/

# 프라이빗 서브넷에 생성할 EC2 인스턴스 #1
resource "aws_instance" "private_server_01" {
  ami           = "ami-0e967ff96936c0c0c"
  instance_type = "t3.small"
  subnet_id     = aws_subnet.app_private_a_01.id
  key_name      = "simple-showcase-key-pair"

  vpc_security_group_ids = [aws_security_group.private_server.id]

  associate_public_ip_address = false

  tags = {
    Name = "simple-showcase-private-server-01"
  }
}

# 프라이빗 서브넷에 생성할 인스턴스 #2
resource "aws_instance" "private_server_02" {
  ami           = "ami-00c29c6110dc266ef"
  instance_type = "t3.small"
  subnet_id     = aws_subnet.app_private_c_01.id
  key_name      = "simple-showcase-key-pair"

  vpc_security_group_ids = [aws_security_group.private_server.id]

  associate_public_ip_address = false

  tags = {
    Name = "simple-showcase-private-server-02"
  }
}

# 내 IP 조회
data "http" "myip" {
  url = "https://checkip.amazonaws.com"
}

/*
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

# Aurora MySQL에 대한 아웃바운드 보안 규칙 추가
resource "aws_vpc_security_group_egress_rule" "mysql" {
  security_group_id = aws_security_group.server.id
  description       = "Allow MySQL outbound traffic"
  from_port         = 3306
  to_port           = 3306
  ip_protocol       = "tcp"
  cidr_ipv4         = aws_vpc.main.cidr_block
}
*/

/*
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
*/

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

# 프라이빗 인스턴스에서 ElastiCache에 대한 아웃바운드 보안 규칙 추가, private_subnet_a로 접근 가능하도록 설정
resource "aws_vpc_security_group_egress_rule" "redis_from_private_to_private_a" {
  security_group_id = aws_security_group.private_server.id
  description       = "Allow ElastiCache outbound traffic"
  from_port         = 6379
  to_port           = 6379
  ip_protocol       = "tcp"
  cidr_ipv4         = aws_subnet.private_a_01.cidr_block
}

# 프라이빗 인스턴스에서 ElastiCache에 대한 아웃바운드 보안 규칙 추가, private_subnet_c로 접근 가능하도록 설정
resource "aws_vpc_security_group_egress_rule" "redis_from_private_to_private_c" {
  security_group_id = aws_security_group.private_server.id
  description       = "Allow ElastiCache outbound traffic"
  from_port         = 6379
  to_port           = 6379
  ip_protocol       = "tcp"
  cidr_ipv4         = aws_subnet.private_c_01.cidr_block
}
