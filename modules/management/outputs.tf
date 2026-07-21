output "jenkins_public_ip" {
  description = "The public IP of the Jenkins master instance (Elastic IP)"
  value       = aws_eip.jenkins_eip.public_ip
}

output "jenkins_instance_id" {
  description = "The instance ID of the Jenkins master EC2"
  value       = aws_instance.jenkins.id
}

output "security_group_id" {
  description = "The security group ID of the Jenkins master"
  value       = aws_security_group.jenkins_sg.id
}
