# Aurora MySQL 클러스터 파라미터 그룹 생성
resource "aws_rds_cluster_parameter_group" "aurora_mysql" {
  family      = "aurora-mysql8.0"
  name        = "simple-showcase-db-cluster-parameter-group-aurora-mysql-8"
  description = "simple-showcase-db-cluster-parameter-group-aurora-mysql-8"

  tags = {
    Name = "simple-showcase-db-cluster-parameter-group-aurora-mysql-8"
  }
}

# Aurora MySQL 인스턴스 파라미터 그룹 생성
resource "aws_db_parameter_group" "aurora_mysql" {
  family      = "aurora-mysql8.0"
  name        = "simple-showcase-db-parameter-group-aurora-mysql-8"
  description = "simple-showcase-db-parameter-group-aurora-mysql-8"

  tags = {
    Name = "simple-showcase-db-parameter-group-aurora-mysql-8"
  }
}

# Aurora MySQL 클러스터 생성
resource "aws_rds_cluster" "aurora_mysql" {
  cluster_identifier     = "simple-showcase-aurora-mysql"
  engine                 = "aurora-mysql"
  engine_version         = "8.0"
  database_name          = "simple_showcase"
  master_username        = "admin"
  master_password        = "CHANGE_THIS_PASSWORD" # TODO: Please change this to your secure password or use AWS Secrets Manager
  db_subnet_group_name   = aws_db_subnet_group.aurora.name
  skip_final_snapshot    = true
  vpc_security_group_ids = [aws_security_group.aurora_mysql.id]

  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.aurora_mysql.name

  tags = {
    Name = "simple-showcase-aurora-mysql"
  }
}

# Aurora MySQL 프라이머리 인스턴스 생성
resource "aws_rds_cluster_instance" "instance_1" {
  identifier              = "simple-showcase-aurora-mysql-instance-1"
  cluster_identifier      = aws_rds_cluster.aurora_mysql.id
  instance_class          = "db.t3.medium"
  engine                  = aws_rds_cluster.aurora_mysql.engine
  engine_version          = aws_rds_cluster.aurora_mysql.engine_version
  db_parameter_group_name = aws_db_parameter_group.aurora_mysql.name

  tags = {
    Name = "simple-showcase-aurora-mysql-instance-1"
  }
}

/*
# Aurora MySQL 세컨더리 인스턴스 생성
resource "aws_rds_cluster_instance" "instance_2" {
  identifier              = "simple-showcase-aurora-mysql-instance-2"
  cluster_identifier      = aws_rds_cluster.aurora_mysql.id
  instance_class          = "db.t3.medium"
  engine                  = aws_rds_cluster.aurora_mysql.engine
  engine_version          = aws_rds_cluster.aurora_mysql.engine_version
  db_parameter_group_name = aws_db_parameter_group.aurora_mysql.name

  tags = {
    Name = "simple-showcase-aurora-mysql-instance-2"
  }
}
*/

# Aurora MySQL 보안 그룹 생성
resource "aws_security_group" "aurora_mysql" {
  name        = "simple-showcase-aurora-mysql-sg"
  description = "Security group for Aurora MySQL cluster"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "simple-showcase-aurora-mysql-sg"
  }
}

# Aurora MySQL에 대한 인바운드 보안 규칙 추가, VPC 내부에서 접근 가능하도록 설정
resource "aws_vpc_security_group_ingress_rule" "mysql_from_vpc" {
  security_group_id = aws_security_group.aurora_mysql.id
  description       = "Allow MySQL inbound traffic"
  from_port         = 3306
  to_port           = 3306
  ip_protocol       = "tcp"
  cidr_ipv4         = aws_vpc.main.cidr_block
}
