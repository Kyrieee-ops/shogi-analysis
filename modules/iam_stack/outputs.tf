output "lambda_execution_role_arn" {
  value       = aws_iam_role.shogi_data_processor_role.arn
  description = "ARN of the Lambda execution role"
}

output "lambda_execution_role_name" {
  value       = aws_iam_role.shogi_data_processor_role.name
  description = "Name of the Lambda execution role"
}

output "glue_crawler_role_arn" {
  value       = aws_iam_role.glue_crawler_role.arn
  description = "ARN of the Glue Crawler role"
}
