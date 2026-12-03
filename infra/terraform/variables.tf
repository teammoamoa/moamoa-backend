# ──────────────────────────────────────
# General
# ──────────────────────────────────────

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-northeast-2"
}

variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
  default     = "moamoa"
}

variable "environment" {
  description = "Environment tag (e.g. prod, staging)"
  type        = string
  default     = "prod"
}

# ──────────────────────────────────────
# Networking
# ──────────────────────────────────────

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "Public subnet CIDR (NAT Gateway)"
  type        = string
  default     = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  description = "Private subnet CIDR (EC2, RDS)"
  type        = string
  default     = "10.0.10.0/24"
}

variable "private_subnet_cidr_2" {
  description = "Second private subnet CIDR (RDS subnet group requirement)"
  type        = string
  default     = "10.0.11.0/24"
}

variable "availability_zone" {
  description = "Primary availability zone"
  type        = string
  default     = "ap-northeast-2a"
}

variable "availability_zone_2" {
  description = "Secondary AZ for RDS subnet group"
  type        = string
  default     = "ap-northeast-2c"
}

# ──────────────────────────────────────
# EC2
# ──────────────────────────────────────

variable "ec2_instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t4g.small"
}

variable "ec2_ami_id" {
  description = "EC2 AMI ID (empty = latest Amazon Linux 2023)"
  type        = string
  default     = ""
}

# ──────────────────────────────────────
# RDS
# ──────────────────────────────────────

variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "db_name" {
  description = "Database name"
  type        = string
  default     = "moamoa"
}

variable "db_username" {
  description = "Database master username"
  type        = string
}

variable "db_password" {
  description = "Database master password"
  type        = string
  sensitive   = true
}

variable "db_allocated_storage" {
  description = "RDS allocated storage in GB"
  type        = number
  default     = 20
}

# ──────────────────────────────────────
# Application
# ──────────────────────────────────────

variable "app_port" {
  description = "Spring Boot application port"
  type        = number
  default     = 8080
}

# ──────────────────────────────────────
# CI/CD
# ──────────────────────────────────────

variable "github_repo" {
  description = "GitHub repository (owner/repo)"
  type        = string
  default     = "teammoamoa/moamoa-backend"
}

variable "github_repo_oidc" {
  description = "GitHub OIDC sub claim prefix (2026-07-15 이후 레포는 owner@ID/repo@ID 형식)"
  type        = string
  default     = "teammoamoa@362322775/moamoa-backend@1475668660"
}
