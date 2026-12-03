# The RDS master password, for the migration scripts. The endpoint and master
# username aren't stored: the scripts look them up with rds:DescribeDBInstances.
resource "aws_ssm_parameter" "password" {
  name             = "${var.ssm_prefix}/rds/master-password"
  description      = "RDS master password (used by the migration scripts)"
  type             = "SecureString"
  value_wo         = ephemeral.random_password.master.result
  value_wo_version = var.password_version
}
