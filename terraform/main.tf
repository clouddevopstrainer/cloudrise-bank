terraform {
 required_providers {
  aws = { source = "hashicorp/aws", version = "~> 5.0" }
 }
}
variable "region" { default = "ap-south-1" }
variable "key_name" { type = string }
variable "admin_cidr" { type = string }
provider "aws" { region = var.region }
data "aws_vpc" "default" { default = true }
data "aws_ami" "ubuntu" {
 most_recent = true
 owners = ["099720109477"]
 filter {
  name = "name"
  values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
 }
}
resource "aws_security_group" "lab" {
 name_prefix = "cloudrise-lab-"
 vpc_id = data.aws_vpc.default.id
 ingress {
  from_port = 22
  to_port = 22
  protocol = "tcp"
  cidr_blocks = [var.admin_cidr]
 }
 ingress {
  from_port = 0
  to_port = 0
  protocol = "-1"
  self = true
 }
 egress {
  from_port = 0
  to_port = 0
  protocol = "-1"
  cidr_blocks = ["0.0.0.0/0"]
 }
}
resource "aws_instance" "lab" {
 for_each = { master = "t3.large", kubernetes = "t3.large", monitoring = "t3.medium" }
 ami = data.aws_ami.ubuntu.id
 instance_type = each.value
 key_name = var.key_name
 vpc_security_group_ids = [aws_security_group.lab.id]
 associate_public_ip_address = true
 root_block_device {
  volume_size = 30
  volume_type = "gp3"
  encrypted = true
 }
 metadata_options { http_tokens = "required" }
 tags = { Name = "cloudrise-${each.key}" }
}
output "public_ips" { value = { for k,v in aws_instance.lab : k => v.public_ip } }
output "private_ips" { value = { for k,v in aws_instance.lab : k => v.private_ip } }
