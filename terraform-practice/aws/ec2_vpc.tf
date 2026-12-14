provider "aws" {
  region = "us-east-1"
}

terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "5.16.1"
    }
  }
}


resource "aws_key_pair" "key" {
  key_name   = "id_rsa"
  public_key = file("~/.ssh/id_rsa.pub")
}

resource "aws_default_vpc" "default_vpc" {

}

variable "ssh_allowed_cidrs" {
  description = "Networks allowed to SSH in, e.g. [\"203.0.113.10/32\"] (your public IP). Never 0.0.0.0/0."
  type        = list(string)

  validation {
    condition     = length(var.ssh_allowed_cidrs) > 0 && !contains(var.ssh_allowed_cidrs, "0.0.0.0/0")
    error_message = "Set ssh_allowed_cidrs to specific networks; opening SSH to 0.0.0.0/0 exposes the instance to internet-wide brute forcing."
  }
}

resource "aws_security_group" "allow_ssh" {
  name        = "allow_ssh"
  description = "Allow ssh inbound traffic"

  # using default VPC
  vpc_id      = aws_default_vpc.default_vpc.id
  ingress {
    description = "SSH from trusted networks"

    # we should allow incoming and outoging
    # TCP packets
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"

    # only the networks you list (was 0.0.0.0/0, i.e. the whole internet)
    cidr_blocks = var.ssh_allowed_cidrs
  }

  tags = {
    Name = "allow_ssh"
  }
}

variable "ami_id" {
  description = "this is ubuntu ami id"
  default     = "ami-053b0d53c279acc90"
}

variable "tags" {
  type = map(string)
  default = {
    "name" = "Simar's ec2"
  }
}

resource "aws_instance" "my_ec2" {
  ami             = var.ami_id
  instance_type   = "t2.micro"

  # refering key which we created earlier
  key_name        = aws_key_pair.key.key_name

  # refering security group created earlier
  security_groups = [aws_security_group.allow_ssh.name]

  # Require IMDSv2 tokens and encrypt the root volume
  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    encrypted = true
  }

  tags = var.tags
}

output "arn" {
  value = aws_instance.my_ec2.arn
}

output "public_ip" {
  value = aws_instance.my_ec2.public_ip
}