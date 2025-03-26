resource "aws_cloudwatch_log_group" "application_logs" {
  name              = "${var.environment}-application-logs"
  retention_in_days = 30

  tags = {
    Name        = "${var.environment}-application-logs"
    Environment = var.environment
  }
}

resource "aws_cloudwatch_log_group" "error_logs" {
  name              = "${var.environment}-error-logs"
  retention_in_days = 30

  tags = {
    Name        = "${var.environment}-error-logs"
    Environment = var.environment
  }
}