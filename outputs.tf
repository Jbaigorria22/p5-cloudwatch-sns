output "sns_topic_arn" {
  description = "ARN del SNS Topic usado para las alertas"
  value       = aws_sns_topic.alerts.arn
}

output "instance_id" {
  description = "ID de la instancia EC2 monitoreada"
  value       = aws_instance.monitored.id
}

output "dashboard_url" {
  description = "URL directa al CloudWatch Dashboard en la consola de AWS"
  value       = "https://${var.aws_region}.console.aws.amazon.com/cloudwatch/home?region=${var.aws_region}#dashboards:name=${aws_cloudwatch_dashboard.main.dashboard_name}"
}
