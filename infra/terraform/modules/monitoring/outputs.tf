output "dashboard_name" {
  value = aws_cloudwatch_dashboard.rds.dashboard_name
}

output "sns_topic_arn" {
  value = aws_sns_topic.alarms.arn
}

output "alarm_names" {
  value = [for a in aws_cloudwatch_metric_alarm.rds : a.alarm_name]
}
