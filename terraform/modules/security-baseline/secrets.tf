resource "aws_secretsmanager_secret" "rds_credentials" {
  name                    = "${var.project_name}/${var.environment}/rds-credentials"
  description             = "Credenciales RDS PostgreSQL para tareas ECS"
  kms_key_id              = aws_kms_key.service_cmk["rds"].arn
  recovery_window_in_days = 30
}

resource "aws_secretsmanager_secret_rotation" "rds_rotation" {
  secret_id           = aws_secretsmanager_secret.rds_credentials.id
  rotation_lambda_arn = "arn:aws:lambda:${data.aws_region.current.name}:${var.aws_account_id}:function:${var.project_name}-rds-secret-rotator"

  rotation_rules {
    automatically_after_days = 30
  }
}