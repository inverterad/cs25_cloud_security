#####
##### --- SECURITY GROUPS ---
#####

#
# --- Security Group för Application Load Balancer ---
#

# --- ALB ---

resource "aws_security_group" "alb_sg" {
  name        = "alb-sg"
  description = "ALB - HTTPS in from CloudFront port 80 ut mot backend"
  vpc_id      = aws_vpc.cloudfront-vpc.id

  tags = { Name = "alb-sg" }
}

# --- BACKEND ---

resource "aws_security_group" "backend_sg" {
  name        = "backend-sg"
  description = "Backend - port 80 in from ALB, port 3306 ut mot DB, 443 ut for SSM"
  vpc_id      = aws_vpc.cloudfront-vpc.id

  tags = { Name = "backend-sg" }
}

# --- DATABASE ---

resource "aws_security_group" "db_sg" {
  name        = "db-sg"
  description = "DB - MySQL in from backend"
  vpc_id      = aws_vpc.cloudfront-vpc.id

  tags = { Name = "db-sg" }
}

# --- SSM ---

resource "aws_security_group" "ssm_endpoint_sg" {
  name        = "ssm-endpoint-sg"
  description = "Allow HTTPS from backend mot SSM endpoints"
  vpc_id      = aws_vpc.cloudfront-vpc.id

  tags = { Name = "ssm-endpoint-sg" }
}

#####
##### --- Regler till Security Groups ---
#####  

# Jag la till detta då Terraform hade problem med cirkulär logik när grupperna refererar till varandra

# --- ALB ---

resource "aws_security_group_rule" "alb_egress_backend" {
  type                     = "egress"
  from_port                = 80
  to_port                  = 80
  protocol                 = "tcp"
  security_group_id        = aws_security_group.alb_sg.id
  source_security_group_id = aws_security_group.backend_sg.id
  description              = "Port 80 ut mot backend"
}

resource "aws_security_group_rule" "alb_ingress_cloudfront" {
  type                     = "ingress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  cidr_blocks              = ["0.0.0.0/0"]
  security_group_id        = aws_security_group.alb_sg.id
  description              = "HTTPS from CloudFront"
}

resource "aws_security_group_rule" "alb_ingress_http" {
  type              = "ingress"
  from_port         = 80
  to_port           = 80
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.alb_sg.id
  description       = "HTTP for testing"
}

# --- BACKEND ---

resource "aws_security_group_rule" "backend_ingress_alb" {
  type                     = "ingress"
  from_port                = 80
  to_port                  = 80
  protocol                 = "tcp"
  security_group_id        = aws_security_group.backend_sg.id
  source_security_group_id = aws_security_group.alb_sg.id
  description              = "Port 80 in from ALB"
}

resource "aws_security_group_rule" "backend_egress_ssm" {
  type                     = "egress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  security_group_id        = aws_security_group.backend_sg.id
  source_security_group_id = aws_security_group.ssm_endpoint_sg.id
  description              = "HTTPS ut mot SSM endpoints"
}

resource "aws_security_group_rule" "backend_egress_db" {
  type                     = "egress"
  from_port                = 3306
  to_port                  = 3306
  protocol                 = "tcp"
  security_group_id        = aws_security_group.backend_sg.id
  source_security_group_id = aws_security_group.db_sg.id
  description              = "MySQL ut mot DB"
}

resource "aws_security_group_rule" "backend_egress_nat" {
  type                     = "egress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  cidr_blocks              = ["0.0.0.0/0"]
  security_group_id        = aws_security_group.backend_sg.id
  description              = "Outgoing via NAT for updartes and external API-calls"
}

# --- DATABASE ---

resource "aws_security_group_rule" "db_ingress_backend" {
  type                     = "ingress"
  from_port                = 3306
  to_port                  = 3306
  protocol                 = "tcp"
  security_group_id        = aws_security_group.db_sg.id
  source_security_group_id = aws_security_group.backend_sg.id
  description              = "MySQL in from backend"
}

resource "aws_security_group_rule" "db_egress_backend" {
  type                     = "egress"
  from_port                = 3306
  to_port                  = 3306
  protocol                 = "tcp"
  security_group_id        = aws_security_group.db_sg.id
  source_security_group_id = aws_security_group.backend_sg.id
  description              = "MySQL svar tillbaka till backend"
}

# --- SSM ---

resource "aws_security_group_rule" "ssm_ingress_backend" {
  type                     = "ingress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  security_group_id        = aws_security_group.ssm_endpoint_sg.id
  source_security_group_id = aws_security_group.backend_sg.id
  description              = "HTTPS from backend"
}