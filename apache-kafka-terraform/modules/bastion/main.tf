data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-arm64-server-*"]
  }
}

resource "aws_instance" "bastion" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.bastion_instance_type
  subnet_id              = var.public_subnet_ids[0]
  security_groups        = [var.bastion_security_group_id]
  key_name               = var.key_pair_name

  user_data = base64encode(templatefile("${path.module}/bastion_install.sh", {}))

  tags = {
    Name = "${var.project_name}-bastion"
  }
}
