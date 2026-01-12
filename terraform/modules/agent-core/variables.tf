variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment (dev, staging, prod)"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "foundation_model" {
  description = "Bedrock foundation model ID"
  type        = string
  default     = "anthropic.claude-3-sonnet-20240229-v1:0"
}

variable "agent_instruction" {
  description = "Instructions for the AI agent"
  type        = string
  default     = <<-EOT
    You are an intelligent AI assistant that can help users with various tasks.
    You have access to action groups that allow you to:
    - Query databases and data lakes
    - Execute data analysis tasks
    - Retrieve information from knowledge bases
    - Perform automated workflows
    
    Always be helpful, accurate, and provide detailed responses.
    When taking actions, explain what you're doing and why.
  EOT
}

variable "idle_session_ttl" {
  description = "Idle session TTL in seconds"
  type        = number
  default     = 3600
}

variable "knowledge_base_bucket_arn" {
  description = "ARN of S3 bucket for knowledge base"
  type        = string
}

variable "action_lambda_arn" {
  description = "ARN of Lambda function for agent actions"
  type        = string
}

variable "action_schema_bucket" {
  description = "S3 bucket containing action group schema"
  type        = string
}

variable "action_schema_key" {
  description = "S3 key for action group OpenAPI schema"
  type        = string
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 30
}

variable "kms_key_id" {
  description = "KMS key ID for encryption"
  type        = string
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
