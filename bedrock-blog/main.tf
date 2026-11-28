terraform {
  required_version = ">= 1.10, < 2.0"
  required_providers {
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.0"
    }
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

locals {
  model_id = "openai.gpt-oss-120b-1:0"
  name     = aws_s3_bucket.drafts.bucket
}

resource "aws_s3_bucket" "drafts" {
  bucket_prefix = "bedrock-blog-drafts-"
}

resource "aws_s3_bucket_public_access_block" "drafts" {
  bucket = aws_s3_bucket.drafts.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_cloudwatch_log_group" "writer" {
  name              = "/aws/lambda/${local.name}"
  retention_in_days = 7
}

resource "aws_iam_role" "writer" {
  name = local.name
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy" "writer" {
  name = "draft-one-article"
  role = aws_iam_role.writer.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "bedrock:InvokeModel"
        Resource = "arn:aws:bedrock:us-east-1::foundation-model/${local.model_id}"
      },
      {
        Effect   = "Allow"
        Action   = "s3:PutObject"
        Resource = "${aws_s3_bucket.drafts.arn}/drafts/*"
      },
      {
        Effect   = "Allow"
        Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = "${aws_cloudwatch_log_group.writer.arn}:log-stream:*"
      }
    ]
  })
}

data "archive_file" "writer" {
  type        = "zip"
  source_file = "${path.module}/draft.py"
  output_path = "${path.module}/draft.zip"
}

resource "aws_lambda_function" "writer" {
  function_name    = local.name
  role             = aws_iam_role.writer.arn
  runtime          = "python3.13"
  handler          = "draft.handler"
  filename         = data.archive_file.writer.output_path
  source_code_hash = data.archive_file.writer.output_base64sha256
  timeout          = 90

  environment {
    variables = {
      DRAFT_BUCKET = aws_s3_bucket.drafts.bucket
      MODEL_ID     = local.model_id
    }
  }

  depends_on = [aws_iam_role_policy.writer, aws_s3_bucket_public_access_block.drafts]
}

output "function_name" {
  value = aws_lambda_function.writer.function_name
}

output "draft_bucket" {
  value = aws_s3_bucket.drafts.bucket
}
