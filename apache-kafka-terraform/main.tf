terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment = var.environment
      Project     = var.project_name
      ManagedBy   = "Terraform"
    }
  }
}

# VPC Module
module "vpc" {
  source = "./modules/vpc"

  project_name            = var.project_name
  environment             = var.environment
  aws_region              = var.aws_region
  vpc_cidr                = var.vpc_cidr
  enable_nat_gateway      = true
  enable_s3_vpc_endpoint  = true

  tags = var.tags
}

# Security Groups Module
module "security_groups" {
  source = "./modules/security_groups"

  project_name = var.project_name
  environment  = var.environment
  vpc_id       = module.vpc.vpc_id
  vpc_cidr     = var.vpc_cidr

  tags = var.tags

  depends_on = [module.vpc]
}

# Apache Kafka Brokers Module (Core Infrastructure)
module "kafka_brokers" {
  source = "./modules/kafka_brokers"

  project_name              = var.project_name
  environment               = var.environment
  aws_region                = var.aws_region
  kafka_broker_count        = var.kafka_broker_count
  kafka_instance_type       = var.kafka_instance_type
  kafka_ebs_volume_size     = var.kafka_ebs_volume_size
  kafka_ebs_volume_type     = var.kafka_ebs_volume_type
  kafka_version             = var.kafka_version
  kafka_jvm_heap_size       = var.kafka_jvm_heap_size
  key_pair_name             = var.key_pair_name
  vpc_id                    = module.vpc.vpc_id
  private_subnet_ids        = module.vpc.private_subnet_ids
  kafka_security_group_id   = module.security_groups.kafka_sg_id
  ebs_encryption_enabled    = var.ebs_encryption_enabled
  enable_monitoring         = var.enable_monitoring

  tags = var.tags

  depends_on = [
    module.vpc,
    module.security_groups
  ]
}

# Monitoring Module (Optional - Prometheus + Grafana)
module "monitoring" {
  count  = var.enable_monitoring ? 1 : 0
  source = "./modules/monitoring"

  project_name                = var.project_name
  environment                 = var.environment
  aws_region                  = var.aws_region
  monitoring_instance_type    = var.monitoring_instance_type
  key_pair_name               = var.key_pair_name
  vpc_id                      = module.vpc.vpc_id
  private_subnet_ids          = module.vpc.private_subnet_ids
  monitoring_security_group_id = module.security_groups.monitoring_sg_id
  kafka_broker_ips            = module.kafka_brokers.broker_ips

  tags = var.tags

  depends_on = [
    module.vpc,
    module.security_groups,
    module.kafka_brokers
  ]
}

# Bastion Host Module (Secure Access)
module "bastion" {
  count  = var.enable_bastion ? 1 : 0
  source = "./modules/bastion"

  project_name           = var.project_name
  environment            = var.environment
  aws_region             = var.aws_region
  bastion_instance_type  = var.bastion_instance_type
  key_pair_name          = var.key_pair_name
  vpc_id                 = module.vpc.vpc_id
  public_subnet_ids      = module.vpc.public_subnet_ids
  bastion_security_group_id = module.security_groups.bastion_sg_id

  tags = var.tags

  depends_on = [
    module.vpc,
    module.security_groups
  ]
}

# CloudWatch Alarms & SNS Topic for Monitoring
resource "aws_sns_topic" "kafka_alerts" {
  count = var.enable_monitoring ? 1 : 0
  name  = "${var.project_name}-kafka-alerts"

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-kafka-alerts"
    }
  )
  lifecycle {
    ignore_changes = ["tags_all"]
  }
}

resource "aws_sns_topic_subscription" "kafka_alerts_email" {
  count     = var.enable_monitoring && var.alert_email != "" ? 1 : 0
  topic_arn = aws_sns_topic.kafka_alerts[0].arn
  protocol  = "email"
  endpoint  = var.alert_email
}
