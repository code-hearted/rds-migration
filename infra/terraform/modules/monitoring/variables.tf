variable "name" {
  description = "Name prefix for resources."
  type        = string
}

variable "db_instance_identifier" {
  description = "RDS instance to monitor (CloudWatch dimension DBInstanceIdentifier)."
  type        = string
}

variable "dashboard_template" {
  description = "Path to the dashboard JSON template."
  type        = string
}

variable "alarm_email" {
  description = "Email subscribed to the alarm topic. Null skips the subscription."
  type        = string
  default     = null
}

variable "cpu_threshold_percent" {
  type    = number
  default = 80
}

variable "free_storage_threshold_gib" {
  type    = number
  default = 2
}

variable "freeable_memory_threshold_mib" {
  type    = number
  default = 100
}

variable "connections_threshold" {
  type    = number
  default = 50
}
