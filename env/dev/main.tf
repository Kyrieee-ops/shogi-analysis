# modules/app_stack/main.tf の先頭に追加
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

# 現在実行しているリージョンの情報を取得
data "aws_region" "current" {}
# 現在のAWSアカウントIDを取得
data "aws_caller_identity" "current" {}

output "region_name" {
  value = data.aws_region.current.name
}

output "account_id" {
  value = data.aws_caller_identity.current.account_id
}


# アプリ基盤の作成 (S3, Lambda, Glue)
module "app" {
  source = "../../modules/app_stack"
  env = var.env
  lambda_execution_role_arn = module.iam.lambda_execution_role_arn
  region = data.aws_region.current.name
  account_id = data.aws_caller_identity.current.account_id
}

# IAMロールの定義
module "iam" {
  source = "../../modules/iam_stack"
  env = var.env
  region = data.aws_region.current.name
  account_id = data.aws_caller_identity.current.account_id
  s3_bucket_name = module.app.s3_bucket_name

}

# 分析基盤の作成 (Glue, Athena)
module "analytics" {
  source = "../../modules/analytics_stack"
  env = var.env
  s3_bucket_name = module.app.s3_bucket_name
  crawler_role_arn = module.iam.glue_crawler_role_arn
}