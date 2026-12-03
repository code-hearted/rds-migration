# Settings for the web page on the source host. The page reads them from
# Parameter Store on every request, like the lab's café app, so the cutover
# is just changing db-host from the local database to the RDS endpoint.

# Password for the limited "appuser" account, created on both databases.
# Letters and digits only, so it is safe inside SQL and shell commands.
ephemeral "random_password" "app" {
  length  = 24
  special = false
}

resource "aws_ssm_parameter" "app_db_host" {
  name        = "${local.ssm_prefix}/app/db-host"
  description = "Database the web page uses: 127.0.0.1 (source) or the RDS endpoint"
  type        = "String"
  value       = "127.0.0.1"

  lifecycle {
    # The cutover changes this value outside Terraform; don't change it back.
    ignore_changes = [value]
  }
}

resource "aws_ssm_parameter" "app_db_user" {
  name  = "${local.ssm_prefix}/app/db-user"
  type  = "String"
  value = "appuser"
}

resource "aws_ssm_parameter" "app_db_password" {
  name             = "${local.ssm_prefix}/app/db-password"
  type             = "SecureString"
  value_wo         = ephemeral.random_password.app.result
  value_wo_version = 1
}

output "web_command" {
  description = "Forward the web page to http://localhost:8080 through Session Manager."
  value       = "aws ssm start-session --region ${var.region} --target ${module.source_host.instance_id} --document-name AWS-StartPortForwardingSession --parameters portNumber=80,localPortNumber=8080"
}