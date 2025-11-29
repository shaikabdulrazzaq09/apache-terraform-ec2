data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-arm64-server-*"]
  }
}

resource "aws_instance" "monitoring" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.monitoring_instance_type
  subnet_id              = var.private_subnet_ids[0]
  security_groups        = [var.monitoring_security_group_id]
  associate_public_ip_address = false

  user_data = base64encode(templatefile("${path.module}/monitoring_install.sh", {
    kafka_broker_ips = join(",", var.kafka_broker_ips)
  }))

  tags = {
    Name = "${var.project_name}-monitoring"
  }
}
