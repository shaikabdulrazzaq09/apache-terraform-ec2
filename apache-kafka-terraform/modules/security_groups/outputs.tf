output "kafka_sg_id" {
  value = aws_security_group.kafka.id
}

output "monitoring_sg_id" {
  value = aws_security_group.monitoring.id
}

output "bastion_sg_id" {
  value = aws_security_group.bastion.id
}
