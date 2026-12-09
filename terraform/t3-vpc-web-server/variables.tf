variable "region" {
  description = "AWS region to build in"
  type        = string
  default     = "eu-west-2"
}

variable "az" {
  description = "AWS availability zone for the subnets"
  type        = string
  default     = "eu-west-2a"
}

variable "vpc_cidr" {
  description = "Address range for the VPC"
  type        = string
  default     = "10.50.0.0/16"


  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr must be a valid CIDR block"
  }
}

variable "public_subnet_cidr" {
  description = "Address range for the public subnet (must sit inside vpc_cidr)"
  type        = string
  default     = "10.50.10.0/24"
}

variable "private_subnet_cidr" {
  description = "Address range for the private subnet (must sit inside vpc_cidr)"
  type        = string
  default     = "10.50.20.0/24"
}
