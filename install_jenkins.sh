#!/bin/bash
# Exit immediately if a command exits with a non-zero status
set -e

echo "Updating system packages..."
sudo apt-get update -y
sudo apt-get upgrade -y

echo "Installing prerequisites (curl, wget, gnupg)..."
sudo apt-get install -y curl wget gnupg

echo "Installing OpenJDK 21..."
sudo apt-get install -y openjdk-21-jdk

echo "Adding Jenkins repository key..."
sudo wget -O /usr/share/keyrings/jenkins-keyring.asc https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key

echo "Adding Jenkins repository..."
echo "deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" | sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null

echo "Updating packages with Jenkins repository..."
sudo apt-get update -y

echo "Installing Jenkins..."
sudo apt-get install -y jenkins

echo "Starting and enabling Jenkins service..."
sudo systemctl start jenkins
sudo systemctl enable jenkins

echo "Jenkins installation completed successfully!"
echo "You can check the initial admin password with: sudo cat /var/lib/jenkins/secrets/initialAdminPassword"
