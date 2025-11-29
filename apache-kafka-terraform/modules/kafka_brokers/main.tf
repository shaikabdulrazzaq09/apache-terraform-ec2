# Get latest Ubuntu AMI
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]  # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-arm64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# IAM Role for Kafka brokers
resource "aws_iam_role" "kafka" {
  name = "${var.project_name}-kafka-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = var.tags
}

# IAM Policy for CloudWatch + EBS access
resource "aws_iam_role_policy" "kafka" {
  name = "${var.project_name}-kafka-policy"
  role = aws_iam_role.kafka.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "cloudwatch:PutMetricData",
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "ec2:DescribeInstances",
          "ec2:DescribeTags"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_instance_profile" "kafka" {
  name = "${var.project_name}-kafka-profile"
  role = aws_iam_role.kafka.name
}

# User data script for Apache Kafka setup
locals {
  kafka_user_data = base64encode(
    templatefile("${path.module}/kafka_install.sh", {
      kafka_version       = var.kafka_version
      kafka_jvm_heap_size = var.kafka_jvm_heap_size
      kafka_broker_count  = var.kafka_broker_count
    })
  )
}

# Apache Kafka Broker Instances
resource "aws_instance" "kafka_broker" {
  count                       = var.kafka_broker_count
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.kafka_instance_type
  subnet_id                   = var.private_subnet_ids[count.index % length(var.private_subnet_ids)]
  security_groups             = [var.kafka_security_group_id]
  iam_instance_profile        = aws_iam_instance_profile.kafka.name
  user_data                   = local.kafka_user_data
  associate_public_ip_address = false
  ebs_optimized               = true

  root_block_device {
    volume_size           = var.kafka_ebs_volume_size
    volume_type           = var.kafka_ebs_volume_type
    delete_on_termination = true
    encrypted             = var.ebs_encryption_enabled
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  monitoring = var.enable_monitoring

  tags = merge(
    var.tags,
    {
      Name       = "${var.project_name}-broker-${count.index + 1}"
      BrokerID   = count.index
      KafkaCluster = var.project_name
    }
  )

  lifecycle {
    ignore_changes = [ami]
  }
}

# CloudWatch Alarms for Broker Health
resource "aws_cloudwatch_metric_alarm" "kafka_cpu" {
  count               = var.enable_monitoring ? var.kafka_broker_count : 0
  alarm_name          = "${var.project_name}-broker-${count.index + 1}-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = 80

  dimensions = {
    InstanceId = aws_instance.kafka_broker[count.index].id
  }

  treat_missing_data = "notBreaching"
}
