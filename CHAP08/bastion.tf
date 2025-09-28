# 배스천 서버 역할을 할 인스턴스
resource "aws_instance" "bastion" {
  ami           = "ami-0e967ff96936c0c0c"
  instance_type = "t3.micro"
  subnet_id     = aws_subnet.public_c_01.id
  key_name      = "simple-showcase-key-pair"

  vpc_security_group_ids = [aws_security_group.bastion.id]

  #associate_public_ip_address = true

  tags = {
    Name = "bastion-server"
  }
}

# 배스천 서버를 위한 보안 그룹
resource "aws_security_group" "bastion" {
  name        = "simple-showcase-bastion-sg"
  description = "Security group for simple showcase bastion"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "simple-showcase-bastion-sg"
  }
}

# 내 IP에서 배스천 서버로 22번 포트에 대한 인바운드 허용
resource "aws_vpc_security_group_ingress_rule" "ssh_for_bastion" {
  security_group_id = aws_security_group.bastion.id
  description       = "SSH from my IP"
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
  cidr_ipv4         = "${chomp(data.http.myip.response_body)}/32"
}

# 배스천 서버에서 VPC 내의 모든 인스턴스로 22번 포트에 대한 아웃바운드 허용
resource "aws_vpc_security_group_egress_rule" "ssh_for_bastion" {
  security_group_id = aws_security_group.bastion.id
  description       = "Allow SSH outbound traffic"
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
  cidr_ipv4         = aws_vpc.main.cidr_block
}
