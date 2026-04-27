locals {
  app_name    = "shogi"
  name_prefix = "${var.env}-${local.app_name}"
}

# Pythonコードを保管するS3バケットの定義
resource "aws_s3_bucket" "analysis_data_bucket" {
  bucket = "${local.name_prefix}-analysis-data-${var.account_id}"
}

# S3のバージョニングを有効化
resource "aws_s3_bucket_versioning" "analysis_data_bucket_versioning" {
  bucket = aws_s3_bucket.analysis_data_bucket.id
  versioning_configuration {
    status = "Enabled"
  }

}

# PythonコードをS3バケットにアップロードするリソース
resource "aws_s3_object" "lambda_code_object" {
  bucket = aws_s3_bucket.analysis_data_bucket.id
  key    = "lambda/lambda_function.zip"
  source = "C:/Users/user/shogi_project/app/lambda_function.zip"
}

# Lambda関数の定義
resource "aws_lambda_function" "shogi_data_connetion" {
  function_name    = "${local.name_prefix}-data-connection"
  role             = var.lambda_execution_role_arn
  handler          = "lambda_function.handler"
  runtime          = "python3.12"
  s3_bucket        = aws_s3_bucket.analysis_data_bucket.id
  s3_key           = aws_s3_object.lambda_code_object.key
  source_code_hash = filebase64sha256("C:/Users/user/shogi_project/app/lambda_function.zip")
  # 環境変数の定義
  environment {
    variables = {
      BUCKET_NAME = "dev-shogi-analysis-data-${var.account_id}"
    }
  }
}

# API Gateway HTTP API の定義
resource "aws_apigatewayv2_api" "shogi_http_api" {
  name          = "${local.name_prefix}-http-api"
  protocol_type = "HTTP"
  description   = "Shogi HTTP API"

  tags = {
    Name = "${local.name_prefix}-http-api"
  }
}



# Lambda関数と統合する場合のAPI Gatewayのリソースと統合の定義
resource "aws_apigatewayv2_integration" "lambda" {
  # lambda_function_arnがnullでなければ、1つリソースを作成、空であれば作成しない
  # count                  = var.lambda_function_arn != null ? 1 : 0
  api_id                 = aws_apigatewayv2_api.shogi_http_api.id
  integration_type       = "AWS_PROXY"
  integration_method     = "POST"
  integration_uri        = aws_lambda_function.shogi_data_connetion.invoke_arn #API GatewayがLambda関数を呼び出すためのURI
  payload_format_version = "2.0"
}

# API GatewayがLambda関数を呼び出すための権限
resource "aws_lambda_permission" "api_gateway" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.shogi_data_connetion.function_name
  principal     = "apigateway.amazonaws.com"
  # リソースベースポリシー
  source_arn    = "${aws_apigatewayv2_api.shogi_http_api.execution_arn}/*/*/upload"
}

# API Gatewayのルート定義
resource "aws_apigatewayv2_route" "upload" {
  api_id    = aws_apigatewayv2_api.shogi_http_api.id
  route_key = "POST /upload"
  target    = "integrations/${aws_apigatewayv2_integration.lambda.id}"
}

resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.shogi_http_api.id
  name        = "$default"
  auto_deploy = true
}
