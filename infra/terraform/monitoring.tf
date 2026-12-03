# Step 3 (feat/monitoring): CloudWatch alarms, dashboard and SNS for RDS.
# Kept in its own file so the earlier branches deploy without it.

module "monitoring" {
  source = "./modules/monitoring"

  name                   = local.name
  db_instance_identifier = module.database.instance_identifier
  alarm_email            = var.alarm_email
  dashboard_template     = "${local.repo_root}/monitoring/dashboard.json.tftpl"
}

output "dashboard_url" {
  description = "CloudWatch dashboard for the RDS instance."
  value       = "https://${var.region}.console.aws.amazon.com/cloudwatch/home?region=${var.region}#dashboards/dashboard/${module.monitoring.dashboard_name}"
}

output "alarm_topic_arn" {
  description = "SNS topic that receives alarm notifications."
  value       = module.monitoring.sns_topic_arn
}
