resource "aws_s3_account_public_access_block" "account" {
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket" "security_logs" {
  # checkov:skip=CKV_AWS_18:Bucket destino de logs de seguridad; habilitar access logging en si mismo genera bucles recursivos
  # checkov:skip=CKV_AWS_144:Baseline single-region; la integridad y durabilidad estan cubiertas por Object Lock COMPLIANCE y versionado
  # checkov:skip=CKV2_AWS_62:Monitoreo de objetos cubierto mediante GuardDuty S3 Protection y CloudTrail
  bucket              = "${var.project_name}-${var.environment}-security-logs-${var.aws_account_id}"
  object_lock_enabled = true

  tags = {
    Name        = "${var.project_name}-security-logs"
    Compliance  = "Ley1581-ISO27001"
    Environment = var.environment
  }
}

resource "aws_s3_bucket_public_access_block" "security_logs" {
  bucket                  = aws_s3_bucket.security_logs.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "security_logs" {
  bucket = aws_s3_bucket.security_logs.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_object_lock_configuration" "security_logs" {
  bucket = aws_s3_bucket.security_logs.id
  rule {
    default_retention {
      mode = "COMPLIANCE"
      days = 365
    }
  }
  depends_on = [aws_s3_bucket_versioning.security_logs]
}

resource "aws_s3_bucket_server_side_encryption_configuration" "security_logs" {
  bucket = aws_s3_bucket.security_logs.id
  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.service_cmk["s3"].arn
      sse_algorithm     = "aws:kms"
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "security_logs" {
  bucket = aws_s3_bucket.security_logs.id
  rule {
    id     = "archive-to-glacier-180d"
    status = "Enabled"
    filter {}
    transition {
      days          = 180
      storage_class = "GLACIER"
    }
    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}