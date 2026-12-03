variable "region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "eu-west-2"
}

variable "project" {
  description = "Name prefix for every resource and the Parameter Store path."
  type        = string
  default     = "rds-migration"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{2,30}$", var.project))
    error_message = "Use 3-31 lowercase letters, digits or hyphens, starting with a letter."
  }
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC (/16 recommended)."
  type        = string
  default     = "10.0.0.0/20"
}

# --- Source host (EC2 + MariaDB) --------------------------------------------

variable "source_instance_type" {
  description = "Instance type for the source host. t3.micro is Free Tier eligible on all accounts."
  type        = string
  default     = "t3.micro"
}

# --- Target database (RDS for MySQL) ----------------------------------------

variable "db_instance_class" {
  description = "RDS instance class. db.t4g.micro is the smallest and Free Tier eligible."
  type        = string
  default     = "db.t4g.micro"
}

variable "db_engine_version" {
  description = "MySQL major version (major.minor only, e.g. 8.4). RDS picks the default minor."
  type        = string
  default     = "8.4"

  validation {
    condition     = can(regex("^\\d+\\.\\d+$", var.db_engine_version))
    error_message = "Use major.minor only, for example 8.4."
  }
}

variable "db_allocated_storage" {
  description = "Storage in GiB. 20 is the Free Tier allowance."
  type        = number
  default     = 20
}

variable "db_multi_az" {
  description = "Run a standby in the second AZ. Doubles the instance cost."
  type        = bool
  default     = false
}

variable "db_deletion_protection" {
  description = "Block deletion of the RDS instance. Keep false for a demo you will destroy."
  type        = bool
  default     = false
}

variable "db_password_version" {
  description = "Bump this number to generate and apply a new master password."
  type        = number
  default     = 1
}

variable "enhanced_monitoring_interval" {
  description = "Enhanced Monitoring interval in seconds (0 disables it; any other value adds CloudWatch Logs usage)."
  type        = number
  default     = 0

  validation {
    condition     = contains([0, 1, 5, 10, 15, 30, 60], var.enhanced_monitoring_interval)
    error_message = "Valid values are 0, 1, 5, 10, 15, 30 or 60."
  }
}

# --- Monitoring --------------------------------------------------------------

variable "alarm_email" {
  description = "Email address subscribed to alarm notifications. Leave null to skip."
  type        = string
  default     = null
}

variable "tags" {
  description = "Extra tags added to every resource."
  type        = map(string)
  default     = {}
}
