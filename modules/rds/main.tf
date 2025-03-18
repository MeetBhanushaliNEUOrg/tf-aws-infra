resource "aws_db_subnet_group" "rds_subnet_group" {
  name        = "${var.environment}-rds-subnet-group"
  description = "RDS subnet group for ${var.environment}"
  subnet_ids  = var.private_subnet_ids

  tags = {
    Name        = "${var.environment}-rds-subnet-group"
    Environment = var.environment
  }
}

# Create DB parameter group
resource "aws_db_parameter_group" "postgres_param_group" {
  name        = "${var.environment}-postgres-params"
  family      = "postgres14"
  description = "Custom parameter group for PostgreSQL"

  # Example parameters - adjust as needed
  parameter {
    name  = "log_connections"
    value = "1"
  }

  parameter {
    name  = "log_disconnections"
    value = "1"
  }

  tags = {
    Name        = "${var.environment}-postgres-params"
    Environment = var.environment
  }
}

resource "aws_db_instance" "rds_instance" {
  identifier               = var.db_identifier
  engine                   = var.db_engine
  engine_version           = var.db_engine_version
  instance_class           = var.db_instance_class
  allocated_storage        = var.allocated_storage
  storage_type             = "gp2"
  db_name                  = var.db_name
  username                 = var.db_username
  password                 = var.db_password
  parameter_group_name     = aws_db_parameter_group.postgres_param_group.name
  skip_final_snapshot      = true
  delete_automated_backups = true
  publicly_accessible      = false
  multi_az                 = false
  vpc_security_group_ids   = [var.db_security_group_id]
  db_subnet_group_name     = aws_db_subnet_group.rds_subnet_group.name
  apply_immediately        = true
  storage_encrypted        = true

  # Associate the IAM role with RDS
  iam_database_authentication_enabled = true

  # Associate the specific role
  domain_iam_role_name = var.ec2_s3_access_role.name

  tags = {
    Name        = "${var.environment}-rds-instance"
    Environment = var.environment
  }
}

# Create the association between RDS instance and IAM role
resource "aws_db_instance_role_association" "rds_role_association" {
  db_instance_identifier = aws_db_instance.rds_instance.identifier
  feature_name           = "s3Import" # Use the appropriate feature name for PostgreSQL
  role_arn               = var.ec2_s3_access_role.arn
}

# User data for EC2 instance
locals {
  user_data = <<-EOF
#!/bin/bash
echo "Setting up environment variables for the application"

# Ensure directory exists
mkdir -p /opt/csye6225/webapp

# Create environment file
cat > /opt/csye6225/webapp/.env << ENVFILE
DB_USERNAME=${aws_db_instance.rds_instance.username}
DB_PASSWORD=${var.db_password}
DB_NAME=${aws_db_instance.rds_instance.db_name}
DB_HOST=${aws_db_instance.rds_instance.address}
DB_PORT=${aws_db_instance.rds_instance.port}
PORT=${var.application_port}
S3_BUCKET=${var.s3_bucket}
NODE_ENV=dev
ENVFILE

# Set permissions
chmod 600 /opt/csye6225/webapp/.env
chown csye6225:csye6225 /opt/csye6225/webapp/.env

# Restart application service
systemctl restart csye6225.service
EOF
}