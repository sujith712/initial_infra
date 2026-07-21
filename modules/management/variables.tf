variable "vpc_id" {
  description = "The ID of the custom VPC"
  type        = string
}

variable "public_subnet_ids" {
  description = "List of public subnet IDs where the EC2 instance can be launched"
  type        = list(string)
}

variable "instance_type" {
  description = "The EC2 instance type for the Jenkins Master"
  type        = string
  default     = "t3.medium"
}

variable "ami_id" {
  description = "The AMI ID to use for the Jenkins Master. If omitted, the latest Ubuntu 22.04 LTS AMI will be used."
  type        = string
  default     = ""
}

variable "key_name" {
  description = "The name of the SSH key pair to allow SSH access to the instance"
  type        = string
  default     = null
}
