variable "aws_region" {
  description = "AWS region for infrastructure deployment"
  type        = string
  default     = "us-west-2"
}

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
  default     = "razzaq-kafka-cluster"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "prod"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

# Apache Kafka Broker Configuration
variable "kafka_broker_count" {
  description = "Number of Kafka brokers (3+ for HA)"
  type        = number
  default     = 3

  validation {
    condition     = var.kafka_broker_count >= 1 && var.kafka_broker_count <= 10
    error_message = "Broker count must be between 1 and 10."
  }
}

variable "kafka_instance_type" {
  description = "EC2 instance type for Kafka brokers"
  type        = string
  default     = "t4g.large"
}

variable "kafka_ebs_volume_size" {
  description = "EBS volume size for Kafka brokers (GB)"
  type        = number
  default     = 100
}

variable "kafka_ebs_volume_type" {
  description = "EBS volume type for Kafka brokers"
  type        = string
  default     = "gp3"
}

variable "kafka_version" {
  description = "Apache Kafka version"
  type        = string
  default     = "3.6.1"
}

variable "kafka_jvm_heap_size" {
  description = "Kafka JVM heap size (MB)"
  type        = number
  default     = 1024
}

variable "ebs_encryption_enabled" {
  description = "Enable EBS volume encryption"
  type        = bool
  default     = true
}

# EC2 Key Pair
variable "key_pair_name" {
  description = "EC2 key pair name for SSH access"
  type        = string
}

# Monitoring Component
variable "enable_monitoring" {
  description = "Deploy Prometheus & Grafana monitoring"
  type        = bool
  default     = true
}

variable "monitoring_instance_type" {
  description = "Instance type for monitoring stack"
  type        = string
  default     = "t4g.large"
}

variable "enable_bastion" {
  description = "Deploy Bastion host for secure access"
  type        = bool
  default     = true
}

variable "bastion_instance_type" {
  description = "Instance type for Bastion host"
  type        = string
  default     = "t4g.micro"
}

variable "alert_email" {
  description = "Email for CloudWatch alerts"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Additional tags for all resources"
  type        = map(string)
  default     = {}
}
