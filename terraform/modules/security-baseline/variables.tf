variable "project_name" {
  description = "Nombre del proyecto"
  type        = string
  default     = "fleetsec"
}

variable "environment" {
  description = "Ambiente de despliegue"
  type        = string
  default     = "prod"
}

variable "vpc_cidr" {
  description = "CIDR principal de la VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "Zonas de disponibilidad (mínimo 2)"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "alert_email" {
  description = "Correo para notificaciones SNS de seguridad"
  type        = string
  default     = "soc@fleetsec.co"
}

variable "aws_account_id" {
  description = "ID de cuenta AWS (mock para validacion offline)"
  type        = string
  default     = "123456789012"
}