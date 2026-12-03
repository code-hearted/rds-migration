data "aws_availability_zones" "available" {
  state = "available"
}

# VPC, subnets, routing and security groups.
module "network" {
  source = "./modules/network"

  name     = local.name
  vpc_cidr = var.vpc_cidr
  azs      = slice(data.aws_availability_zones.available.names, 0, 2)
}

# Target: RDS for MySQL, with its master password in Parameter Store.
module "database" {
  source = "./modules/database"

  name                = local.name
  subnet_ids          = module.network.private_subnet_ids
  security_group_id   = module.network.db_security_group_id
  db_name             = local.db_name
  instance_class      = var.db_instance_class
  engine_version      = var.db_engine_version
  allocated_storage   = var.db_allocated_storage
  multi_az            = var.db_multi_az
  deletion_protection = var.db_deletion_protection
  password_version    = var.db_password_version
  monitoring_interval = var.enhanced_monitoring_interval
  ssm_prefix          = local.ssm_prefix
}

# Source: EC2 host with MariaDB and the web page, reached through Session Manager.
module "source_host" {
  source = "./modules/compute"

  name              = local.name
  subnet_id         = module.network.public_subnet_id
  security_group_id = module.network.app_security_group_id
  instance_type     = var.source_instance_type
  ssm_prefix        = local.ssm_prefix

  # Plain script that builds the "existing system": MariaDB, sample data and
  # the web page. The migration code is cloned onto the host separately.
  user_data = file("${path.module}/../scripts/user-data.sh")

  # The script reads the app password from Parameter Store at first boot.
  depends_on = [
    aws_ssm_parameter.app_db_host,
    aws_ssm_parameter.app_db_user,
    aws_ssm_parameter.app_db_password,
  ]
}
