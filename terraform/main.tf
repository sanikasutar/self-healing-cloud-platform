terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "instance_id" {
  description = "Existing AWS EC2 instance ID"
  type        = string
}

data "aws_caller_identity" "current" {}

data "aws_instance" "project" {
  instance_id = var.instance_id
}

output "aws_account_id" {
  value = data.aws_caller_identity.current.account_id
}

output "instance_details" {
  value = {
    instance_id   = data.aws_instance.project.id
    instance_type = data.aws_instance.project.instance_type
    public_ip     = data.aws_instance.project.public_ip
    private_ip    = data.aws_instance.project.private_ip
    vpc_id        = data.aws_instance.project.vpc_id
    state         = data.aws_instance.project.instance_state
  }
}
