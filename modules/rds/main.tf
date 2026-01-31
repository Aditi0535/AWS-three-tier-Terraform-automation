resource "aws_db_subnet_group" "default" {
  name       = "${var.project_name}-sng"
  subnet_ids = var.db_subnet_ids
  tags       = { Name = "${var.project_name}-db-subnet-group" }
}

resource "aws_db_instance" "primary" {
  identifier              = "${var.project_name}-primary-db"
  allocated_storage       = 20
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  username                = var.db_username
  password                = var.db_password
  db_subnet_group_name    = aws_db_subnet_group.default.name
  vpc_security_group_ids  = [var.rds_sg_id]
  multi_az                = true
  backup_retention_period = 7
  apply_immediately       = true
  skip_final_snapshot     = true
}

resource "aws_db_instance" "replica" {
  identifier          = "${var.project_name}-read-replica"
  instance_class      = "db.t3.micro"
  replicate_source_db = aws_db_instance.primary.identifier
  skip_final_snapshot = true
}