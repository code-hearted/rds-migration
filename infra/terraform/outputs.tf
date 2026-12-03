output "source_instance_id" {
  description = "ID of the EC2 host running the source MariaDB."
  value       = module.source_host.instance_id
}

output "connect_command" {
  description = "Open a shell on the source host through Session Manager."
  value       = "aws ssm start-session --target ${module.source_host.instance_id} --region ${var.region}"
}

output "rds_endpoint" {
  description = "Hostname of the RDS for MySQL instance (private)."
  value       = module.database.address
}

output "rds_instance_identifier" {
  description = "Identifier of the RDS instance (the CloudWatch dimension)."
  value       = module.database.instance_identifier
}

output "ssm_parameter_prefix" {
  description = "Parameter Store path: app/* for the web page, rds/master-password for the scripts."
  value       = local.ssm_prefix
}
