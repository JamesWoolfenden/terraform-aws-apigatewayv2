# holden:ignore:HLD_TF_026
module "apiv2" {
  source           = "../../"
  kms_key_id       = aws_kms_key.pike.arn
  integration_type = "AWS_PROXY"
  integration_uri  = aws_lambda_function.echo.invoke_arn
}

data "aws_caller_identity" "current" {}

data "archive_file" "echo" {
  type        = "zip"
  output_path = "${path.module}/echo.zip"

  source {
    filename = "index.py"
    content  = <<-PY
      import json


      def handler(event, context):
          return {
              "statusCode": 200,
              "body": json.dumps({"echo": event.get("body")}),
          }
    PY
  }
}

resource "aws_iam_role" "lambda" {
  name                 = "pike-example-lambda"
  max_session_duration = 3600

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "AllowLambdaAssumeRole"
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = aws_iam_role.lambda.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_sqs_queue" "dlq" {
  name              = "pike-example-echo-dlq"
  kms_master_key_id = aws_kms_key.pike.arn
}

resource "aws_iam_role_policy" "lambda_dlq_and_kms" {
  name = "pike-example-lambda-dlq-kms"
  role = aws_iam_role.lambda.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "AllowDlqSend"
        Effect   = "Allow"
        Action   = "sqs:SendMessage"
        Resource = aws_sqs_queue.dlq.arn
      },
      {
        Sid      = "AllowCmkUse"
        Effect   = "Allow"
        Action   = ["kms:Decrypt", "kms:GenerateDataKey"]
        Resource = aws_kms_key.pike.arn
      }
    ]
  })
}

# holden:ignore:HLD_AWS_192 -- code signing needs an AWS Signer pipeline; out of scope for this example's local zip
# holden:ignore:HLD_AWS_022 -- running in a VPC needs subnets/NAT wiring; out of scope for this example
# holden:ignore:HLD_AWS_042 -- no environment variables are set, so there is nothing for a KMS key to encrypt
resource "aws_lambda_function" "echo" {
  # checkov:skip=CKV_AWS_272: code signing needs an AWS Signer pipeline; out of scope for this example's local zip
  # checkov:skip=CKV_AWS_117: running in a VPC needs subnets/NAT wiring; out of scope for this example
  function_name                  = "pike-example-echo"
  role                           = aws_iam_role.lambda.arn
  handler                        = "index.handler"
  runtime                        = "python3.13"
  filename                       = data.archive_file.echo.output_path
  source_code_hash               = data.archive_file.echo.output_base64sha256
  memory_size                    = 128
  reserved_concurrent_executions = 5

  dead_letter_config {
    target_arn = aws_sqs_queue.dlq.arn
  }

  tracing_config {
    mode = "Active"
  }
}

resource "aws_lambda_permission" "apigw" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.echo.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${module.apiv2.execution_arn}/*/*"
}

resource "aws_kms_key" "pike" {
  # checkov:skip=CKV2_AWS_64: For example only, key policy managed via IAM
  enable_key_rotation     = true
  deletion_window_in_days = 7
  lifecycle {
    prevent_destroy = true
  }
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid    = "Enable IAM User Permissions"
      Effect = "Allow"
      Principal = {
        AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
      }
      Action   = "kms:*"
      Resource = "*"
    }]
  })
}
