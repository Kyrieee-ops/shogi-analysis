# Glueのデータカタログの定義
# Glueで作るものはCatalogs, Databases, Tables, Crawlers

locals {
  app_name    = "shogi"
  name_prefix = "${var.env}-${local.app_name}"
}

# Glue Catalogの作成（デフォルトカタログはAWSが提供するため、明示的な作成は不要）
# 必要に応じてカスタムカタログを作成する場合はここに追加

# Glueデータベースの定義
resource "aws_glue_catalog_database" "shogi_database" {
  name = "shogi_wars_db"
}

# Glue クローラーの定義
resource "aws_glue_crawler" "shogi_crawler" {
  name          = "${local.name_prefix}-crawler"
  database_name = aws_glue_catalog_database.shogi_database.name
  role          = var.crawler_role_arn

  s3_target {
    path = "s3://${var.s3_bucket_name}/data/"
  }
}

