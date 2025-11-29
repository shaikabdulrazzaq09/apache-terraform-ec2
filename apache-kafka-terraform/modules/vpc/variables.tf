variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "enable_nat_gateway" {
  type    = bool
  default = true
}

variable "enable_s3_vpc_endpoint" {
  type    = bool
  default = true
}

variable "tags" {
  type = map(string)
}
