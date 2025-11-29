output "public_ip" {
  value = aws_instance.bastion.public_ip
}

output "security_group_id" {
  value = tolist(aws_instance.bastion.vpc_security_group_ids)[0]
}
