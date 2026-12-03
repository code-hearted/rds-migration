variable "name" {
  description = "Name prefix for resources."
  type        = string
}

variable "subnet_ids" {
  description = "Private subnets (two AZs) for the DB subnet group."
  type        = list(string)
}

variable "security_group_id" {
  description = "Security group attached to the RDS instance."
  type        = string
}

variable "db_name" {
  description = "Initial database created on the instance."
  type        = string
}

variable "master_username" {
  description = "Master user name."
  type        = string
  default     = "dbadmin"
}

variable "instance_class" {
  type = string
}

variable "engine_version" {
  description = "MySQL major.minor version, e.g. 8.4."
  type        = string
}

variable "allocated_storage" {
  type = number
}

variable "multi_az" {
  type = bool
}

variable "deletion_protection" {
  description = "Also controls the final snapshot: protected instances keep one on delete."
  type        = bool
}

variable "password_version" {
  description = "Increment to rotate the master password."
  type        = number
}

variable "monitoring_interval" {
  description = "Enhanced Monitoring interval in seconds (0 disables)."
  type        = number
}

variable "ssm_prefix" {
  description = "Parameter Store path prefix, e.g. /rds-migration."
  type        = string
}
