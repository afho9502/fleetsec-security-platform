module "security_baseline" {
  source = "./modules/security-baseline"

  project_name       = "fleetsec"
  environment        = "prod"
  vpc_cidr           = "10.0.0.0/16"
  availability_zones = ["us-east-1a", "us-east-1b"]
  alert_email        = "soc@fleetsec.co"
  aws_account_id     = "123456789012"
}
