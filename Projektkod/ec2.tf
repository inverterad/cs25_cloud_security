#####
##### --- IAM-roll för Backend ---
#####

resource "aws_iam_role" "backend_role" {
  name = "backend-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })

  tags = { Name = "backend-role" }
}

resource "aws_iam_role_policy_attachment" "backend_ssm" {
  role       = aws_iam_role.backend_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "backend_ssm_profile" {
  name = "backend-ssm-profile"
  role = aws_iam_role.backend_role.name
}

resource "aws_iam_role_policy" "backend_rds_policy" {
  name = "backend-rds-policy"
  role = aws_iam_role.backend_role.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "RDSAccess"
      Effect   = "Allow"
      Action   = ["rds-db:connect"]
      Resource = "arn:aws:rds-db:eu-north-1:*:dbuser:*/admin"
    }]
  })
}

#####
##### --- EC2 Backend-instanser ---
#####

resource "aws_instance" "backend_a" {
  ami                    = "ami-0a0823e4ea064404d"
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.private_app_a.id
  vpc_security_group_ids = [aws_security_group.backend_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.backend_ssm_profile.name

  user_data = <<-EOF
    #!/bin/bash
    dnf install -y nginx

    # Ta bort server-blocket ur nginx.conf
    sed -i '/^    server {/,/^    }$/d' /etc/nginx/nginx.conf

    # Skapa en nginx-konfiguration med /api/ location
    cat > /etc/nginx/conf.d/api.conf << 'NGINXCONF'
    server {
        listen 80;

        location /api/ {
            default_type application/json;
            return 200 '{"status": "ok", "message": "This is CloudFront A/01!"}';
        }

        location / {
            root /usr/share/nginx/html;
            index index.html;
        }
    }
    NGINXCONF

    # Ta bort default nginx-konfigurationen så den inte krockar
    rm -f /etc/nginx/conf.d/default.conf

    systemctl enable --now nginx
  EOF

  tags = { Name = "backend-a" }
}

resource "aws_instance" "backend_b" {
  ami                    = "ami-0a0823e4ea064404d"
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.private_app_b.id
  vpc_security_group_ids = [aws_security_group.backend_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.backend_ssm_profile.name

  user_data = <<-EOF
    #!/bin/bash
    dnf install -y nginx
    
    # Ta bort server-blocket ur nginx.conf
    sed -i '/^    server {/,/^    }$/d' /etc/nginx/nginx.conf

    # Skapa en nginx-konfiguration med /api/ location
    cat > /etc/nginx/conf.d/api.conf << 'NGINXCONF'
    server {
        listen 80;

        location /api/ {
            default_type application/json;
            return 200 '{"status": "ok", "message": "This is CloudFront B/02!"}';
        }

        location / {
            root /usr/share/nginx/html;
            index index.html;
        }
    }
    NGINXCONF

    # Ta bort default nginx-konfigurationen så den inte krockar
    rm -f /etc/nginx/conf.d/default.conf

    systemctl enable --now nginx
  EOF

  tags = { Name = "backend-b" }
}