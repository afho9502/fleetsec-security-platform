output "vpc_id" {
  description = "ID de la VPC principal"
  value       = aws_vpc.main.id
}

output "alb_security_group_id" {
  description = "ID del Security Group para adjuntar al ALB"
  value       = aws_security_group.alb.id
}

output "app_security_group_id" {
  description = "ID del Security Group para adjuntar a los servicios ECS"
  value       = aws_security_group.app.id
}

output "rds_security_group_id" {
  description = "ID del Security Group adjunto a RDS"
  value       = aws_security_group.rds.id
}

output "security_logs_bucket_name" {
  description = "Nombre del bucket S3 inmutable para logs de seguridad"
  value       = aws_s3_bucket.security_logs.id
}
