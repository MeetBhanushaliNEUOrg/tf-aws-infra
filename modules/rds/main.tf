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
  kms_key_id               = var.kms_key_id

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
# Create CloudWatch agent configuration
cat > /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json << 'CWAGENTCONFIG'
{
  "agent": {
    "metrics_collection_interval": 60,
    "run_as_user": "csye6225"
  },
  "logs": {
    "logs_collected": {
      "files": {
        "collect_list": [
          {
            "file_path": "/var/log/webapp/application.log",
            "log_group_name": "${var.environment}-application-logs",
            "log_stream_name": "{instance_id}-application",
            "timezone": "UTC"
          },
          {
            "file_path": "/var/log/webapp/error.log",
            "log_group_name": "${var.environment}-error-logs",
            "log_stream_name": "{instance_id}-error",
            "timezone": "UTC"
          }
        ]
      }
    }
  },
  "metrics": {
    "namespace": "WebAppMetrics",
    "metrics_collected": {
      "statsd": {
        "service_address": ":8125",
        "metrics_collection_interval": 60,
        "metrics_aggregation_interval": 60
      },
      "cpu": {
        "resources": ["*"],
        "measurement": ["cpu_usage_idle", "cpu_usage_user", "cpu_usage_system"],
        "totalcpu": true
      },
      "mem": {
        "measurement": ["mem_used_percent"]
      },
      "disk": {
        "resources": ["/"],
        "measurement": ["used_percent", "inodes_free"]
      },
      "netstat": {
        "measurement": ["tcp_established", "tcp_time_wait"]
      }
    }
  }
}
CWAGENTCONFIG

echo "Setting up environment variables for the application"

# Ensure directory exists
mkdir -p /opt/csye6225/webapp

# Use AWS CLI to get DB credentials from Secrets Manager
if [ -x "$(command -v aws)" ]; then
  echo "Retrieving DB credentials from AWS Secrets Manager"
  
  # Get the secret
  SECRET=$(aws secretsmanager get-secret-value --secret-id ${var.environment}-db-credentials --region ${var.aws_region} --query SecretString --output text)
  
  # Parse JSON
  DB_USERNAME=$(echo $SECRET | jq -r '.username')
  DB_PASSWORD=$(echo $SECRET | jq -r '.password')
  DB_NAME=$(echo $SECRET | jq -r '.dbname')
  DB_HOST=$(echo $SECRET | jq -r '.host')
  DB_PORT=$(echo $SECRET | jq -r '.port')
  
  # Create environment file
  cat > /opt/csye6225/webapp/.env << ENVFILE
DB_USERNAME=$DB_USERNAME
DB_PASSWORD=$DB_PASSWORD
DB_NAME=$DB_NAME
DB_HOST=$DB_HOST
DB_PORT=$DB_PORT
PORT=${var.application_port}
S3_BUCKET=${var.s3_bucket}
NODE_ENV=dev
ENVFILE
else
  echo "AWS CLI not found, using direct values"
  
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
fi

# Set permissions
chmod 600 /opt/csye6225/webapp/.env
chown csye6225:csye6225 /opt/csye6225/webapp/.env

# Ensure log directory exists
mkdir -p /var/log/webapp
chown -R csye6225:csye6225 /var/log/webapp

# Start/restart the CloudWatch agent
systemctl enable amazon-cloudwatch-agent
systemctl restart amazon-cloudwatch-agent

# Restart application service
systemctl restart csye6225.service
EOF
}