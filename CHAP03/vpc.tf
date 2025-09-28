# VPC 생성
resource "aws_vpc" "main" {
  cidr_block = "10.1.0.0/16"

  tags = {
    Name = "simple-showcase-vpc-apne2"
  }
}

# A존 퍼블릭 서브넷 생성
resource "aws_subnet" "public_a_01" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.1.0.0/24"
  availability_zone       = "ap-northeast-2a"
  map_public_ip_on_launch = true

  tags = {
    Name = "public-subnet-a-01"
  }
}

# 인터넷 게이트웨이 생성
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "simple-showcase-vpc-apne2-igw"
  }
}

# 퍼블릭 서브넷을 위한 라우팅 테이블 생성
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "public-subnet-route-table"
  }
}

# 퍼블릭 서브넷을 위한 라우팅 규칙 생성
resource "aws_route" "public" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}

# 퍼블릭 서브넷을 위한 라우팅 테이블과 A존 퍼블릭 서브넷 연결
resource "aws_route_table_association" "public_a_01" {
  subnet_id      = aws_subnet.public_a_01.id
  route_table_id = aws_route_table.public.id
}

# A 존에 프라이빗 서브넷 생성
resource "aws_subnet" "private_a_01" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.1.10.0/24"
  availability_zone = "ap-northeast-2a"

  tags = {
    Name = "private-subnet-a-01"
  }
}

# C 존에 프라이빗 서브넷 생성
resource "aws_subnet" "private_c_01" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.1.11.0/24"
  availability_zone = "ap-northeast-2c"

  tags = {
    Name = "private-subnet-c-01"
  }
}

# Aurora DB 서브넷 그룹 생성
resource "aws_db_subnet_group" "aurora" {
  name        = "simple-showcase-db-subnet-group"
  description = "Aurora DB subnet group for simple showcase"
  subnet_ids  = [aws_subnet.private_a_01.id, aws_subnet.private_c_01.id]

  tags = {
    Name = "simple-showcase-db-subnet-group"
  }
}
