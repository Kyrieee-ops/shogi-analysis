# envディレクトリの変数を受け取るための空の変数を定義
variable "env" {
  type = string
}

variable  "s3_bucket_name" {
  type = string
}

variable "crawler_role_arn" {
  type = string
  description = "ARN of the Glue Crawler role (defined in iam_stack)"
}