variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "kafka_broker_count" {
  type = number
}

variable "kafka_instance_type" {
  type = string
}

variable "kafka_ebs_volume_size" {
  type = number
}

variable "kafka_ebs_volume_type" {
  type = string
}

variable "kafka_version" {
  type = string
}

variable "kafka_jvm_heap_size" {
  type = number
}

variable "key_pair_name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "kafka_security_group_id" {
  type = string
}

variable "ebs_encryption_enabled" {
  type = bool
}

variable "enable_monitoring" {
  type = bool
}

variable "tags" {
  type = map(string)
}
