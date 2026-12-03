output "cloudfront_domain" {
  description = "CloudFront distribution domain name"
  value       = aws_cloudfront_distribution.main.domain_name
}

output "cloudfront_id" {
  description = "CloudFront distribution ID"
  value       = aws_cloudfront_distribution.main.id
}

output "rds_endpoint" {
  description = "RDS instance endpoint"
  value       = aws_db_instance.main.endpoint
}

output "ec2_instance_id" {
  description = "EC2 instance ID (use with SSM: aws ssm start-session --target <id>)"
  value       = aws_instance.main.id
}

output "nat_gateway_public_ip" {
  description = "NAT Gateway public IP"
  value       = aws_eip.nat.public_ip
}

output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

output "deploy_s3_bucket" {
  description = "S3 bucket for deployment artifacts"
  value       = aws_s3_bucket.deploy.id
}

output "github_deploy_role_arn" {
  description = "IAM Role ARN for GitHub Actions OIDC (CD)"
  value       = aws_iam_role.github_deploy.arn
}

output "github_infra_role_arn" {
  description = "IAM Role ARN for GitHub Actions OIDC (Infra)"
  value       = aws_iam_role.github_infra.arn
}
