locals {
  app_name    = "shogi"
  name_prefix = "${var.env}-${local.app_name}"
}

# Lambda実行ロールの作成
resource "aws_iam_role" "shogi_data_processor_role" {
  name = "shogi-data-processor-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# CloudWatch Logsのカスタムポリシー（インラインポリシー）
resource "aws_iam_role_policy" "cloudwatch_logs" {
  name   = "${local.name_prefix}-cloudwatch-logs-policy"
  role   = aws_iam_role.shogi_data_processor_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = "logs:CreateLogGroup"
        Resource = "arn:aws:logs:${var.region}:${var.account_id}:*"
      },
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = [
          "arn:aws:logs:${var.region}:${var.account_id}:log-group:/aws/lambda/shogi-data-processor:*"
        ]
      }
    ]
  })
}

# AmazonS3FullAccessポリシーのアタッチ
resource "aws_iam_role_policy_attachment" "s3_full_access" {
  role       = aws_iam_role.shogi_data_processor_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
}

# Glue Crawler用ロールの作成
resource "aws_iam_role" "glue_crawler_role" {
  name = "${local.name_prefix}-glue-crawler-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "glue.amazonaws.com"
        },
        "Action": "sts:AssumeRole",
          "Condition": {
              "StringEquals": {
                  "aws:SourceAccount": "${var.account_id}"
              }
          }
      }
    ]
  })
}

# Glue Crawlerに必要なS3アクセスポリシー
resource "aws_iam_role_policy" "glue_s3_access" {
  name   = "${local.name_prefix}-glue-s3-access"
  role   = aws_iam_role.glue_crawler_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject"
        ],
        Resource = [
          "arn:aws:s3:::${var.s3_bucket_name}/data/*"
        ],
        "Condition": {
          "StringEquals": {
            "aws:ResourceAccount": "${var.account_id}"
              }
          }
      }
    ]
  })
}

# AmazonS3FullAccessポリシーのアタッチ
resource "aws_iam_role_policy_attachment" "glue_service_role" {
  role       = aws_iam_role.glue_crawler_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole"
}
