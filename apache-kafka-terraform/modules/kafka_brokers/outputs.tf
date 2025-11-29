output "bootstrap_servers" {
  description = "Apache Kafka bootstrap servers"
  value       = join(",", [for i in aws_instance.kafka_broker : "${i.private_ip}:9092"])
}

output "broker_ips" {
  description = "Private IP addresses of Kafka brokers"
  value       = aws_instance.kafka_broker[*].private_ip
}

output "broker_instance_ids" {
  description = "Kafka broker EC2 instance IDs"
  value       = aws_instance.kafka_broker[*].id
}
