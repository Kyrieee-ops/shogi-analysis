output "api_endpoint" {
  value = aws_apigatewayv2_stage.default.invoke_url
  description = "API Gateway endpoint URL"
}

output "lambda_function_name" {
  value = aws_lambda_function.shogi_data_connetion.function_name
}

output "s3_bucket_name" {
  value = aws_s3_bucket.analysis_data_bucket.id
}