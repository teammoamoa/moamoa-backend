aws_region    = "ap-northeast-2"
project_name  = "moamoa"
environment   = "prod"

vpc_cidr              = "10.0.0.0/16"
public_subnet_cidr    = "10.0.1.0/24"
private_subnet_cidr   = "10.0.10.0/24"
private_subnet_cidr_2 = "10.0.11.0/24"
availability_zone     = "ap-northeast-2a"
availability_zone_2   = "ap-northeast-2c"

ec2_instance_type = "t3.small"

db_instance_class    = "db.t3.micro"
db_name              = "moamoa"
db_allocated_storage = 20

app_port = 8080
