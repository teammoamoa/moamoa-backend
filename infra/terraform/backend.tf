terraform {
  backend "s3" {
    bucket  = "moamoa-terraform-state"
    key     = "prod/terraform.tfstate"
    region  = "ap-northeast-2"
    encrypt = true
  }
}
