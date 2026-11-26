data "aws_region" "current" {}

locals {
  kms_services = toset(["rds", "s3", "ecs"])
}

resource "aws_kms_key" "service_cmk" {
  for_each                = local.kms_services
  description             = "${var.project_name}-${var.environment}-${each.key}-cmk"
  deletion_window_in_days = 30
  enable_key_rotation     = true

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "EnableAccountRootManagement"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${var.aws_account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "AllowCloudWatchLogs"
        Effect = "Allow"
        Principal = {
          Service = "logs.${data.aws_region.current.name}.amazonaws.com"
        }
        Action = [
          "kms:Encrypt*",
          "kms:Decrypt*",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:Describe*"
        ]
        Resource = "*"
      }
    ]
  })

  tags = {
    Name        = "${var.project_name}-${each.key}-cmk"
    Environment = var.environment
  }
}

resource "aws_kms_alias" "service_cmk_alias" {
  for_each      = local.kms_services
  name          = "alias/${var.project_name}-${var.environment}-${each.key}"
  target_key_id = aws_kms_key.service_cmk[each.key].key_id
}