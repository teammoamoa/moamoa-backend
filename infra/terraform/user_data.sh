#!/bin/bash
set -euo pipefail

# Install Java 17 (Amazon Corretto)
dnf install -y java-17-amazon-corretto-headless

# Create application user and directory
useradd -r -s /sbin/nologin moamoa
mkdir -p /opt/moamoa
chown moamoa:moamoa /opt/moamoa

# Create systemd service
cat > /etc/systemd/system/moamoa.service <<'SERVICE'
[Unit]
Description=Moamoa Spring Boot Application
After=network.target

[Service]
Type=simple
User=moamoa
Group=moamoa
WorkingDirectory=/opt/moamoa
ExecStart=/usr/bin/java -jar /opt/moamoa/moamoa.jar
Restart=on-failure
RestartSec=10

Environment=SPRING_PROFILES_ACTIVE=prod
Environment=MYSQL_HOST=${mysql_host}
Environment=MYSQL_PORT=${mysql_port}
Environment=MYSQL_DB=${mysql_db}
Environment=MYSQL_USERNAME=${mysql_username}
Environment=MYSQL_PASSWORD=${mysql_password}
Environment=SERVER_PORT=${app_port}

[Install]
WantedBy=multi-user.target
SERVICE

systemctl daemon-reload
systemctl enable moamoa

# Ensure SSM Agent is running
systemctl enable amazon-ssm-agent
systemctl restart amazon-ssm-agent
