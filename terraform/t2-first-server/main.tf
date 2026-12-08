terraform {
    required_version = ">= 1.10"

    required_providers {
        aws = {
            source  = "hashicorp/aws"
            version = "~> 6.0"
        }
    }
}

provider "aws" {
    region = "eu-west-2"

    default_tags {
        tags = {
            Project   = "aws-training"
            ManagedBy = "terraform"
            Lesson    = "t2"
        }
    }
}

data "aws_ami" "ubuntu" {
    most_recent = true
    owners      = ["099720109477"] # canonical

    filter {
        name   = "name"
        values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-arm64-server-*"]
    }
}

data "aws_subnet" "default" {
    default_for_az = true
    availability_zone = "eu-west-2a"
}

resource "aws_instance" "first" {
    ami           = data.aws_ami.ubuntu.id
    instance_type = "t4g.nano"
    associate_public_ip_address = false

    metadata_options {
        http_tokens = "required"
    }

tags = {
    Name = "t2-first-server"
}

subnet_id = data.aws_subnet.default.id
}

output "ami_id" {
    value = data.aws_ami.ubuntu.id
}