# Generate a random database password
resource "random_password" "db_password" {
  length           = 16
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

# Create a secret for database credentials
resource "aws_secretsmanager_secret" "db_credentials" {
  name                    = "${var.environment}-db-credentials-${formatdate("YYYYMMDD", timestamp())}"
  description             = "Database credentials for RDS instance"
  kms_key_id              = aws_kms_key.secrets_kms_key_id.arn
  recovery_window_in_days = 0

  tags = {
    Name        = "${var.environment}-db-credentials"
    Environment = var.environment
  }
}

# Store the database credentials in the secret
resource "aws_secretsmanager_secret_version" "db_credentials" {
  secret_id = aws_secretsmanager_secret.db_credentials.id
  secret_string = jsonencode({
    username = var.db_username
    password = random_password.db_password.result
    engine   = "postgres"
    host     = module.rds.db_instance_address
    port     = module.rds.db_instance_port
    dbname   = 5
  })

  depends_on = [
    module.rds
  ]
}