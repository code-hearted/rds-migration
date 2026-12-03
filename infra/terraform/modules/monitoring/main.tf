data "aws_region" "current" {}

# --- Notifications -----------------------------------------------------------

resource "aws_sns_topic" "alarms" {
  name              = "${var.name}-alarms"
  kms_master_key_id = "alias/aws/sns"
}

resource "aws_sns_topic_subscription" "email" {
  count = var.alarm_email == null ? 0 : 1

  topic_arn = aws_sns_topic.alarms.arn
  protocol  = "email"
  endpoint  = var.alarm_email
}

# --- Alarms ------------------------------------------------------------------

locals {
  alarms = {
    cpu-high = {
      metric      = "CPUUtilization"
      statistic   = "Average"
      operator    = "GreaterThanThreshold"
      threshold   = var.cpu_threshold_percent
      description = "CPU above ${var.cpu_threshold_percent}% for 15 minutes"
    }
    storage-low = {
      metric      = "FreeStorageSpace"
      statistic   = "Minimum"
      operator    = "LessThanThreshold"
      threshold   = var.free_storage_threshold_gib * 1024 * 1024 * 1024
      description = "Less than ${var.free_storage_threshold_gib} GiB of free storage"
    }
    memory-low = {
      metric      = "FreeableMemory"
      statistic   = "Minimum"
      operator    = "LessThanThreshold"
      threshold   = var.freeable_memory_threshold_mib * 1024 * 1024
      description = "Less than ${var.freeable_memory_threshold_mib} MiB of freeable memory"
    }
    connections-high = {
      metric      = "DatabaseConnections"
      statistic   = "Maximum"
      operator    = "GreaterThanThreshold"
      threshold   = var.connections_threshold
      description = "More than ${var.connections_threshold} open connections"
    }
  }
}

resource "aws_cloudwatch_metric_alarm" "rds" {
  for_each = local.alarms

  alarm_name        = "${var.name}-rds-${each.key}"
  alarm_description = each.value.description

  namespace   = "AWS/RDS"
  metric_name = each.value.metric
  dimensions  = { DBInstanceIdentifier = var.db_instance_identifier }
  statistic   = each.value.statistic

  comparison_operator = each.value.operator
  threshold           = each.value.threshold
  period              = 300
  evaluation_periods  = 3
  datapoints_to_alarm = 3
  treat_missing_data  = "missing"

  alarm_actions = [aws_sns_topic.alarms.arn]
  ok_actions    = [aws_sns_topic.alarms.arn]
}

# --- Dashboard ---------------------------------------------------------------
# Layout lives in /monitoring/dashboard.json.tftpl so it can be edited
# (or exported from the console) without touching Terraform code.

resource "aws_cloudwatch_dashboard" "rds" {
  dashboard_name = "${var.name}-rds"

  dashboard_body = templatefile(var.dashboard_template, {
    region     = data.aws_region.current.region
    db_id      = var.db_instance_identifier
    alarm_arns = [for a in aws_cloudwatch_metric_alarm.rds : a.arn]
  })
}
