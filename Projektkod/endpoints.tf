#####
##### --- VPC Endpoints för SSM ---
#####

# Jag behöver tre olika endpoints för att kunna nå mina maskiner även om min NAT gateway är nere.

resource "aws_vpc_endpoint" "ssm" {
  vpc_id              = aws_vpc.cloudfront-vpc.id
  service_name        = "com.amazonaws.eu-north-1.ssm"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = [aws_subnet.private_app_a.id, aws_subnet.private_app_b.id]
  security_group_ids  = [aws_security_group.ssm_endpoint_sg.id]
  private_dns_enabled = true

  tags = { Name = "endpoint-ssm" }
}

resource "aws_vpc_endpoint" "ssmmessages" {
  vpc_id              = aws_vpc.cloudfront-vpc.id
  service_name        = "com.amazonaws.eu-north-1.ssmmessages"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = [aws_subnet.private_app_a.id, aws_subnet.private_app_b.id]
  security_group_ids  = [aws_security_group.ssm_endpoint_sg.id]
  private_dns_enabled = true

  tags = { Name = "endpoint-ssmmessages" }
}

resource "aws_vpc_endpoint" "ec2messages" {
  vpc_id              = aws_vpc.cloudfront-vpc.id
  service_name        = "com.amazonaws.eu-north-1.ec2messages"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = [aws_subnet.private_app_a.id, aws_subnet.private_app_b.id]
  security_group_ids  = [aws_security_group.ssm_endpoint_sg.id]
  private_dns_enabled = true

  tags = { Name = "endpoint-ec2messages" }
}

#####
##### --- S3 Gateway Endpoint ---
#####

resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.cloudfront-vpc.id
  service_name      = "com.amazonaws.eu-north-1.s3"
  vpc_endpoint_type = "Gateway"

  route_table_ids = [
    aws_route_table.private_app_a.id,
    aws_route_table.private_app_b.id
  ]

  tags = { Name = "endpoint-s3" }
}