# ============================================================================
# Lambda Functions for Agent Actions
# ============================================================================

# Lambda Execution Role
resource "aws_iam_role" "lambda_role" {
  name = "${var.project_name}-${var.environment}-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })

  tags = var.tags
}

# Lambda Basic Execution Policy
resource "aws_iam_role_policy_attachment" "lambda_basic" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Lambda VPC Execution Policy
resource "aws_iam_role_policy_attachment" "lambda_vpc" {
  count      = var.vpc_config != null ? 1 : 0
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
}

# Custom Lambda Policy for AWS Services
resource "aws_iam_role_policy" "lambda_custom" {
  name = "${var.project_name}-${var.environment}-lambda-custom-policy"
  role = aws_iam_role.lambda_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "dynamodb:GetItem",
          "dynamodb:PutItem",
          "dynamodb:UpdateItem",
          "dynamodb:Query",
          "dynamodb:Scan"
        ]
        Resource = var.dynamodb_table_arns
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket"
        ]
        Resource = var.s3_bucket_arns
      },
      {
        Effect = "Allow"
        Action = [
          "rds-data:ExecuteStatement",
          "rds-data:BatchExecuteStatement"
        ]
        Resource = var.rds_cluster_arns
      },
      {
        Effect = "Allow"
        Action = [
          "athena:StartQueryExecution",
          "athena:GetQueryExecution",
          "athena:GetQueryResults"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "glue:GetTable",
          "glue:GetDatabase",
          "glue:GetPartitions"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue"
        ]
        Resource = var.secrets_manager_arns
      },
      {
        Effect = "Allow"
        Action = [
          "kms:Decrypt",
          "kms:DescribeKey"
        ]
        Resource = var.kms_key_arn
      }
    ]
  })
}

# Lambda Function for Agent Actions
resource "aws_lambda_function" "agent_actions" {
  filename         = var.lambda_zip_path
  function_name    = "${var.project_name}-${var.environment}-agent-actions"
  role            = aws_iam_role.lambda_role.arn
  handler         = "index.handler"
  source_code_hash = filebase64sha256(var.lambda_zip_path)
  runtime         = "python3.12"
  timeout         = var.timeout
  memory_size     = var.memory_size

  environment {
    variables = merge(
      {
        ENVIRONMENT        = var.environment
        DYNAMODB_TABLE     = var.dynamodb_table_name
        S3_BUCKET          = var.s3_bucket_name
        RDS_CLUSTER_ARN    = var.rds_cluster_arn
        ATHENA_DATABASE    = var.athena_database
        ATHENA_OUTPUT_BUCKET = var.athena_output_bucket
      },
      var.environment_variables
    )
  }

  dynamic "vpc_config" {
    for_each = var.vpc_config != null ? [var.vpc_config] : []
    content {
      subnet_ids         = vpc_config.value.subnet_ids
      security_group_ids = vpc_config.value.security_group_ids
    }
  }

  kms_key_arn = var.kms_key_arn

  tags = var.tags
}

# Lambda Permission for Bedrock Agent
resource "aws_lambda_permission" "bedrock_invoke" {
  count         = var.bedrock_agent_arn != "" ? 1 : 0
  statement_id  = "AllowBedrockAgentInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.agent_actions.function_name
  principal     = "bedrock.amazonaws.com"
  source_arn    = var.bedrock_agent_arn
}

# CloudWatch Log Group
resource "aws_cloudwatch_log_group" "lambda_logs" {
  name              = "/aws/lambda/${aws_lambda_function.agent_actions.function_name}"
  retention_in_days = var.log_retention_days
  kms_key_id        = var.kms_key_arn

  tags = var.tags
}

# Lambda Function for Data Processing
resource "aws_lambda_function" "data_processor" {
  filename         = var.data_processor_zip_path
  function_name    = "${var.project_name}-${var.environment}-data-processor"
  role            = aws_iam_role.lambda_role.arn
  handler         = "processor.handler"
  source_code_hash = filebase64sha256(var.data_processor_zip_path)
  runtime         = "python3.12"
  timeout         = 300
  memory_size     = 1024

  environment {
    variables = {
      ENVIRONMENT     = var.environment
      GLUE_DATABASE   = var.glue_database
      S3_OUTPUT_PATH  = var.s3_output_path
    }
  }

  dynamic "vpc_config" {
    for_each = var.vpc_config != null ? [var.vpc_config] : []
    content {
      subnet_ids         = vpc_config.value.subnet_ids
      security_group_ids = vpc_config.value.security_group_ids
    }
  }

  tags = var.tags
}
