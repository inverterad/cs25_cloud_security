#####
##### --- RDS ---
#####

resource "aws_db_subnet_group" "main" {
  name       = "main-db-subnet-group"
  subnet_ids = [aws_subnet.private_db_a.id, aws_subnet.private_db_b.id]

  tags = { Name = "main-db-subnet-group" }
}

resource "aws_db_instance" "master" {
  identifier           = "master-db"
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  allocated_storage    = 20
  db_name              = "maindb"
  username             = "admin"
  password             = "temppassword123!"
  db_subnet_group_name = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  iam_database_authentication_enabled = true
  availability_zone    = "eu-north-1a"
  skip_final_snapshot  = true

  tags = { Name = "master-db" }
}

### Andra databas-instansen, kommer inte aktiveras i och med projektet då det är lite mer avancerat att koppla ihop det och så långt har vi inte studerat.

# resource "aws_db_instance" "read_replica" {
#   identifier           = "read-replica-db"
#   replicate_source_db  = aws_db_instance.master.identifier
#   instance_class       = "db.t3.micro"
#   availability_zone    = "eu-north-1b"
#   skip_final_snapshot  = true

#   tags = { Name = "read-replica-db" }
# }