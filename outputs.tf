output "vpc_id" {
  description = "The ID of the custom VPC"
  value       = module.network.vpc_id
}

output "public_subnet_ids" {
  description = "List of IDs of the public subnets"
  value       = module.network.public_subnet_ids
}

output "jenkins_public_ip" {
  description = "The public EIP assigned to the Jenkins Master instance"
  value       = module.management.jenkins_public_ip
}

output "jenkins_instance_id" {
  description = "The Instance ID of the Jenkins Master"
  value       = module.management.jenkins_instance_id
}
