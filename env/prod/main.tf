# アプリ基盤の作成 (S3, Lambda, Glue)
module "app" {
  source = "../../modules/app_stack"
  env = var.env
    lambda_execution_role_arn = module.iam.lambda_execution_role_arn
}

# IAMロールの定義
module "iam" {
  source = "../../modules/iam_stack"
  env = var.env
}

# 分析基盤の作成 (Athena)
module "analytics" {
  source = "../../modules/analytics_stack"
  env = var.env
}