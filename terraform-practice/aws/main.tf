terraform {
required_providers {
        aws = {
        source  = "hashicorp/aws"
        version = "~> 4.16"
}
}
        required_version = ">= 1.2.0"
}

provider "aws" {
region = "us-east-1"
}

locals {
	instances = {"Devendra":"ami-0b0dcb5067f052a63","Braj":"ami-08c40ec9ead489470","Abrar":"ami-08c40ec9ead489470","Nimo":"ami-0b0dcb5067f052a63"}
}

resource "aws_instance" "aws_ec2_test" {
        for_each = local.instances
        ami = each.value
        instance_type = "t2.micro"

        # Require IMDSv2 tokens and encrypt the root volume
        metadata_options {
          http_endpoint = "enabled"
          http_tokens   = "required"
        }
        root_block_device {
          encrypted = true
        }

        tags = {
     Name = each.key
  }
}
