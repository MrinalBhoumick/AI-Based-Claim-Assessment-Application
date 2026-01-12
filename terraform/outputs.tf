# ============================================================================
# Terraform Outputs
# ============================================================================

# Agent Core Outputs
output "agent_id" {
  description = "Bedrock Agent ID"
  value       = module.agent_core.agent_id
}

output "agent_arn" {
  description = "Bedrock Agent ARN"
  value       = module.agent_core.agent_arn
}

output "agent_alias_id" {
  description = "Agent alias ID"
  value       = module.agent_core.agent_alias_id
}

# Networking Outputs
output "vpc_id" {
  description = "VPC ID"
  value       = module.networking.vpc_id
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = module.networking.private_subnet_ids
}

# Database Outputs
output "aurora_cluster_endpoint" {
  description = "Aurora cluster endpoint"
  value       = module.databases.aurora_cluster_endpoint
  sensitive   = true
}

output "redis_primary_endpoint" {
  description = "Redis primary endpoint"
  value       = module.databases.redis_primary_endpoint
  sensitive   = true
}

output "dynamodb_agent_state_table" {
  description = "DynamoDB agent state table name"
  value       = module.databases.dynamodb_agent_state_table_name
}

# Data Foundation Outputs
output "data_lake_bucket" {
  description = "Data lake S3 bucket name"
  value       = module.data_foundation.data_lake_bucket_name
}

output "knowledge_base_bucket" {
  description = "Knowledge base S3 bucket name"
  value       = module.data_foundation.knowledge_base_bucket_name
}

output "glue_database_name" {
  description = "Glue catalog database name"
  value       = module.data_foundation.glue_database_name
}

output "athena_workgroup" {
  description = "Athena workgroup name"
  value       = module.data_foundation.athena_workgroup_name
}

# Lambda Outputs
output "agent_actions_function_name" {
  description = "Agent actions Lambda function name"
  value       = module.lambda.agent_actions_function_name
}

# Security Outputs
output "kms_key_id" {
  description = "KMS key ID"
  value       = module.security.kms_key_id
}

output "cloudtrail_name" {
  description = "CloudTrail name"
  value       = module.security.cloudtrail_name
}

# Summary Output
output "deployment_summary" {
  description = "Deployment summary"
  value = {
    project_name = var.project_name
    environment  = var.environment
    region       = var.aws_region
    agent_id     = module.agent_core.agent_id
    vpc_id       = module.networking.vpc_id
  }
}
