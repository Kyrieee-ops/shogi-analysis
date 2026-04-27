# envディレクトリの変数を受け取るための空の変数を定義
variable "env" {
  type = string
}

variable "lambda_execution_role_arn" {
  type        = string
  description = "IAM Role ARN for Lambda execution (defined in iam_stack)"
}

variable "region" {
  type = string
}

variable "account_id" {
  type = string
}