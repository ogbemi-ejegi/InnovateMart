terraform {
  backend "s3" {
    bucket = "innovatemart-terraform-state-bucket" 
    key    = "global/eks/terraform.tfstate"
    region = "eu-west-2"
  }
}