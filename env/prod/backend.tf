terraform {
  backend "s3" {
    bucket = "tfstate-bucket-xxxxxxxxxxxx" 
    key    = "prod/terraform.tfstate"
    region = "ap-northeast-1"
  }
}