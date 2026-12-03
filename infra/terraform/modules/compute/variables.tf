variable "name" {
  description = "Name prefix for resources."
  type        = string
}

variable "subnet_id" {
  description = "Subnet for the instance (needs outbound HTTPS)."
  type        = string
}

variable "security_group_id" {
  type = string
}

variable "instance_type" {
  type = string
}

variable "ssm_prefix" {
  description = "Parameter Store path the instance may read."
  type        = string
}

variable "user_data" {
  description = "Script EC2 runs once at first boot (MariaDB and the sample database)."
  type        = string
}
