variable "aws_region" {
  description = "The target AWS region to deploy all resources"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "The CIDR block for the custom VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for the public subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "instance_type" {
  description = "The EC2 instance type for the Jenkins Master"
  type        = string
  default     = "t3.medium"
}

variable "ami_id" {
  description = "Custom AMI ID for the Jenkins Master. Defaults to latest Ubuntu 22.04 LTS if blank."
  type        = string
  default     = ""
}

variable "key_name" {
  description = "Name of the SSH key pair"
  type        = string
  default     = null
}
