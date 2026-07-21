data "aws_ami" "ubuntu" {
  count       = var.ami_id == "" ? 1 : 0
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["099720109477"] # Canonical
}

locals {
  ami_id = var.ami_id == "" ? data.aws_ami.ubuntu[0].id : var.ami_id
}

resource "aws_security_group" "jenkins_sg" {
  name        = "jenkins-master-sg"
  description = "Allow inbound SSH, HTTP, HTTPS, and Jenkins UI traffic"
  vpc_id      = var.vpc_id

  ingress {
    description = "SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP access"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS access"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Direct Jenkins UI Access"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

  tags = {
    Name = "dhl-jenkins-sg"
  }
}

resource "aws_instance" "jenkins" {
  ami                    = local.ami_id
  instance_type          = var.instance_type
  subnet_id              = var.public_subnet_ids[0]
  vpc_security_group_ids = [aws_security_group.jenkins_sg.id]
  key_name               = var.key_name

  root_block_device {
    volume_size           = 30
    volume_type           = "gp3"
    delete_on_termination = false
    tags = {
      Name = "dhl-jenkins-root-volume"
    }
  }

  user_data = <<-EOF
              #!/bin/bash
              set -e

              # Update packages
              apt-get update -y
              apt-get upgrade -y

              # Install curl and wget
              apt-get install -y curl wget gnupg

              # Install OpenJDK 17
              apt-get install -y openjdk-21-jdk

              # Install Jenkins stable release keys and repo
              wget -O /usr/share/keyrings/jenkins-keyring.asc https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key
              echo "deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" | tee /etc/apt/sources.list.d/jenkins.list > /dev/null

              # Update packages and install Jenkins
              apt-get update -y
              apt-get install -y jenkins

              # Start and enable Jenkins
              systemctl start jenkins
              systemctl enable jenkins

              # Install Nginx
              apt-get install -y nginx

              # Configure Nginx as a reverse proxy
              cat << 'NGINX_CONF' > /etc/nginx/sites-available/default
              server {
                  listen 80 default_server;
                  listen [::]:80 default_server;

                  server_name _;

                  location / {
                      proxy_pass http://localhost:8080;
                      proxy_set_header Host $host;
                      proxy_set_header X-Real-IP $remote_addr;
                      proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
                      proxy_set_header X-Forwarded-Proto $scheme;
                  }
              }
              NGINX_CONF

              # Restart and enable Nginx
              systemctl restart nginx
              systemctl enable nginx
              EOF

  tags = {
    Name = "dhl-jenkins-master"
  }
}

resource "aws_eip" "jenkins_eip" {
  domain = "vpc"

  tags = {
    Name = "dhl-jenkins-eip"
  }
}

resource "aws_eip_association" "jenkins_eip_assoc" {
  instance_id   = aws_instance.jenkins.id
  allocation_id = aws_eip.jenkins_eip.id
}
