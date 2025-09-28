resource "aws_elasticache_subnet_group" "cache_subnet" {
  name       = "simple-showcase-elasticache-subnet"
  subnet_ids = [aws_subnet.private_a_01.id, aws_subnet.private_c_01.id]
}

resource "aws_elasticache_parameter_group" "redis_params" {
  family = "redis7"
  name   = "simple-showcase-redis-params"

  tags = {
    Name = "simple-showcase-redis-params"
  }
}

resource "aws_elasticache_replication_group" "simple_showcase_redis" {
  replication_group_id       = "simple-showcase-redis"
  description                = "Redis for simple showcase"
  engine                     = "redis"
  engine_version             = "7.1"
  node_type                  = "cache.t3.micro"
  num_cache_clusters         = 2
  parameter_group_name       = aws_elasticache_parameter_group.redis_params.name
  subnet_group_name          = aws_elasticache_subnet_group.cache_subnet.name
  security_group_ids         = [aws_security_group.elasticache.id]
  automatic_failover_enabled = true
  multi_az_enabled           = true

  tags = {
    Name = "simple-showcase-redis"
  }
}

resource "aws_security_group" "elasticache" {
  name        = "simple-showcase-elasticache-sg"
  description = "Security group for simple showcase elasticache"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "simple-showcase-elasticache-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "elasticache_ingress" {
  security_group_id = aws_security_group.elasticache.id
  description       = "Elasticache from VPC"
  from_port         = 6379
  to_port           = 6379
  ip_protocol       = "tcp"
  cidr_ipv4         = aws_vpc.main.cidr_block
}
