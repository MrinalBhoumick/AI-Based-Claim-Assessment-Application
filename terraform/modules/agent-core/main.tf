# ============================================================================
# AWS Bedrock Agent Core Module
# Production-grade Agentic AI with action groups and knowledge bases
# ============================================================================

# Bedrock Agent IAM Role
resource "aws_iam_role" "bedrock_agent_role" {
  name = "${var.project_name}-${var.environment}-bedrock-agent-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "bedrock.amazonaws.com"
        }
        Condition = {
          StringEquals = {
            "aws:SourceAccount" = data.aws_caller_identity.current.account_id
          }
          ArnLike = {
            "aws:SourceArn" = "arn:aws:bedrock:${var.aws_region}:${data.aws_caller_identity.current.account_id}:agent/*"
          }
        }
      }
    ]
  })

  tags = var.tags
}

# Bedrock Agent Policy
resource "aws_iam_role_policy" "bedrock_agent_policy" {
  name = "${var.project_name}-${var.environment}-bedrock-agent-policy"
  role = aws_iam_role.bedrock_agent_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "bedrock:InvokeModel",
          "bedrock:InvokeModelWithResponseStream"
        ]
        Resource = "arn:aws:bedrock:${var.aws_region}::foundation-model/*"
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          var.knowledge_base_bucket_arn,
          "${var.knowledge_base_bucket_arn}/*"
        ]
      }
    ]
  })
}

# Bedrock Agent
resource "aws_bedrockagent_agent" "main" {
  agent_name              = "${var.project_name}-${var.environment}-agent"
  agent_resource_role_arn = aws_iam_role.bedrock_agent_role.arn
  foundation_model        = var.foundation_model
  instruction             = var.agent_instruction

  description = "Production-grade AI agent with action groups and knowledge base integration"

  idle_session_ttl_in_seconds = var.idle_session_ttl

  tags = var.tags
}

# Agent Action Group IAM Role
resource "aws_iam_role" "action_group_role" {
  name = "${var.project_name}-${var.environment}-action-group-role"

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

# Attach Lambda execution policy
resource "aws_iam_role_policy_attachment" "action_group_lambda_policy" {
  role       = aws_iam_role.action_group_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Agent Action Group - COMMENTED OUT DUE TO OPENAPI VALIDATION ISSUES
# Can be added manually via AWS Console after deployment
# resource "aws_bedrockagent_agent_action_group" "main" {
#   action_group_name          = "${var.project_name}-actions"
#   agent_id                   = aws_bedrockagent_agent.main.agent_id
#   agent_version              = "DRAFT"
#   skip_resource_in_use_check = true

#   action_group_executor {
#     lambda = var.action_lambda_arn
#   }

#   api_schema {
#     s3 {
#       s3_bucket_name = var.action_schema_bucket
#       s3_object_key  = var.action_schema_key
#     }
#   }

#   description = "Action group for agent to execute tasks"
  
#   depends_on = [aws_s3_object.action_schema]
# }

# Upload action group schema to S3 (for manual configuration later)
resource "aws_s3_object" "action_schema" {
  bucket  = var.action_schema_bucket
  key     = var.action_schema_key
  content = file("${path.root}/../agent-schemas/action-groups/bedrock-compatible-schema.json")
  
  content_type = "application/json"
}

# Agent Alias for production deployment
resource "aws_bedrockagent_agent_alias" "production" {
  agent_alias_name = "${var.environment}-alias"
  agent_id         = aws_bedrockagent_agent.main.agent_id
  description      = "Production alias for ${var.environment} environment"

  tags = var.tags
}

# CloudWatch Log Group for Agent
resource "aws_cloudwatch_log_group" "agent_logs" {
  name              = "/aws/bedrock/agent/${var.project_name}-${var.environment}"
  retention_in_days = var.log_retention_days
  # KMS encryption removed - CloudWatch Logs uses default encryption

  tags = var.tags
}

# Data source for current AWS account
data "aws_caller_identity" "current" {}
