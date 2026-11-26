locals {
  waf_scopes = {
    alb        = "REGIONAL"
    cloudfront = "CLOUDFRONT"
  }
}

resource "aws_wafv2_web_acl" "fleetsec" {
  for_each    = local.waf_scopes
  name        = "${var.project_name}-${var.environment}-waf-${each.key}"
  description = "WAF v2 para ${each.key} - FleetSec"
  scope       = each.value

  default_action {
    allow {}
  }

  # 1. Geo-restriccion: permitir solo CO, PE, US
  rule {
    name     = "GeoRestrictionAllowList"
    priority = 1
    action {
      block {}
    }
    statement {
      not_statement {
        statement {
          geo_match_statement {
            country_codes = ["CO", "PE", "US"]
          }
        }
      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "GeoRestriction"
      sampled_requests_enabled   = true
    }
  }

  # 2. Rate limiting: 1,000 req / 5 min por IP en endpoint de autenticacion
  rule {
    name     = "AuthEndpointRateLimit"
    priority = 2
    action {
      block {}
    }
    statement {
      rate_based_statement {
        limit              = 1000
        aggregate_key_type = "IP"
        scope_down_statement {
          byte_match_statement {
            field_to_match {
              uri_path {}
            }
            positional_constraint = "STARTS_WITH"
            search_string         = "/auth/login"
            text_transformation {
              priority = 0
              type     = "LOWERCASE"
            }
          }
        }
      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "AuthRateLimit"
      sampled_requests_enabled   = true
    }
  }

  # 3. SQLi RuleSet en BLOCK
  rule {
    name     = "AWSManagedRulesSQLiRuleSet"
    priority = 3
    override_action {
      none {}
    }
    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesSQLiRuleSet"
        vendor_name = "AWS"
      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "SQLiRuleSet"
      sampled_requests_enabled   = true
    }
  }

  # 4. KnownBadInputs RuleSet en BLOCK
  rule {
    name     = "AWSManagedRulesKnownBadInputsRuleSet"
    priority = 4
    override_action {
      none {}
    }
    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesKnownBadInputsRuleSet"
        vendor_name = "AWS"
      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "KnownBadInputsRuleSet"
      sampled_requests_enabled   = true
    }
  }

  # 5. CommonRuleSet (BLOCK por defecto, SizeRestrictions_BODY en COUNT para payloads de telemetria)
  rule {
    name     = "AWSManagedRulesCommonRuleSet"
    priority = 5
    override_action {
      none {}
    }
    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesCommonRuleSet"
        vendor_name = "AWS"
        rule_action_override {
          name = "SizeRestrictions_BODY"
          action_to_use {
            count {}
          }
        }
      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "CommonRuleSet"
      sampled_requests_enabled   = true
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "${var.project_name}-waf-${each.key}"
    sampled_requests_enabled   = true
  }
}

resource "aws_cloudwatch_log_group" "waf_logs" {
  for_each          = local.waf_scopes
  name              = "aws-waf-logs-${var.project_name}-${var.environment}-${each.key}"
  retention_in_days = 365
  kms_key_id        = aws_kms_key.service_cmk["s3"].arn
}

resource "aws_wafv2_web_acl_logging_configuration" "fleetsec" {
  for_each                = local.waf_scopes
  log_destination_configs = [aws_cloudwatch_log_group.waf_logs[each.key].arn]
  resource_arn            = aws_wafv2_web_acl.fleetsec[each.key].arn
}