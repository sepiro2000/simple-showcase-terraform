# AMI 생성을 위한 EC2 인스턴스
resource "aws_instance" "deploy_ec2" {
  ami           = "ami-00c29c6110dc266ef"
  instance_type = "t3.small"
  subnet_id     = aws_subnet.public_a_01.id
  key_name      = "simple-showcase-key-pair"

  vpc_security_group_ids = [aws_security_group.private_server.id]

  iam_instance_profile = aws_iam_instance_profile.ec2_cloudwatch_agent.name

  #associate_public_ip_address = true

  tags = {
    Name = "simple-showcase-deploy-ec2"
  }
}
