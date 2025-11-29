# VPC Outputs
output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "vpc_cidr" {
  description = "VPC CIDR block"
  value       = module.vpc.vpc_cidr
}

# Apache Kafka Broker Outputs
output "kafka_bootstrap_servers" {
  description = "Apache Kafka bootstrap servers (internal)"
  value       = module.kafka_brokers.bootstrap_servers
}

output "kafka_broker_ips" {
  description = "Private IP addresses of Kafka brokers"
  value       = module.kafka_brokers.broker_ips
}

output "kafka_broker_ids" {
  description = "Kafka broker EC2 instance IDs"
  value       = module.kafka_brokers.broker_instance_ids
}

# Monitoring Outputs
output "grafana_url" {
  description = "Grafana dashboard URL for Kafka metrics"
  value       = var.enable_monitoring ? "http://${module.monitoring[0].monitoring_private_ip}:3000" : null
}

output "prometheus_url" {
  description = "Prometheus URL for Kafka metrics"
  value       = var.enable_monitoring ? "http://${module.monitoring[0].monitoring_private_ip}:9090" : null
}

output "grafana_admin_password" {
  description = "Grafana default password (change immediately)"
  value       = var.enable_monitoring ? "admin" : null
  sensitive   = true
}

# Bastion Outputs
output "bastion_public_ip" {
  description = "Bastion host public IP address"
  value       = var.enable_bastion ? module.bastion[0].public_ip : null
}

output "bastion_security_group_id" {
  description = "Bastion security group ID"
  value       = var.enable_bastion ? module.bastion[0].security_group_id : null
}

# SNS Topic for Alerts
output "sns_topic_arn" {
  description = "SNS topic ARN for Kafka alerts"
  value       = var.enable_monitoring ? aws_sns_topic.kafka_alerts[0].arn : null
}

# Connection Info
output "kafka_connection_info" {
  description = "How to connect to Kafka cluster"
  value = {
    bootstrap_servers = module.kafka_brokers.bootstrap_servers
    broker_ips        = module.kafka_brokers.broker_ips
    via_bastion       = "ssh -i <key.pem> ubuntu@${var.enable_bastion ? module.bastion[0].public_ip : "bastion-ip"}"
  }
}

output "deployment_summary" {
  description = "Apache Kafka deployment summary"
  value = {
    kafka_brokers    = var.kafka_broker_count
    instance_type    = var.kafka_instance_type
    kafka_version    = var.kafka_version
    monitoring       = var.enable_monitoring
    bastion_enabled  = var.enable_bastion
  }
}
