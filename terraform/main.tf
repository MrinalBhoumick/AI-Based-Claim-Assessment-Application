# ============================================================================
# Main Terraform Configuration - AWS Agentic AI Platform
# ============================================================================

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
      Owner       = var.owner
    }
  }
}

# Local variables
locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Security Module - KMS, CloudTrail
module "security" {
  source = "./modules/security"

  project_name       = var.project_name
  environment        = var.environment
  log_retention_days = var.log_retention_days

  tags = local.common_tags
}

# Networking Module - VPC, Subnets, Security Groups
module "networking" {
  source = "./modules/networking"

  project_name        = var.project_name
  environment         = var.environment
  aws_region          = var.aws_region
  vpc_cidr            = var.vpc_cidr
  availability_zones  = var.availability_zones
  single_nat_gateway  = var.single_nat_gateway

  tags = local.common_tags
}

# Data Foundation Module - S3, Lake Formation, Glue, Athena
module "data_foundation" {
  source = "./modules/data-foundation"

  project_name       = var.project_name
  environment        = var.environment
  kms_key_arn        = module.security.kms_key_arn
  log_retention_days = var.log_retention_days

  tags = local.common_tags

  depends_on = [module.security]
}

# Databases Module - RDS Aurora, DynamoDB, Redis
module "databases" {
  source = "./modules/databases"

  project_name                  = var.project_name
  environment                   = var.environment
  kms_key_arn                   = module.security.kms_key_arn
  private_subnet_ids            = module.networking.private_subnet_ids
  database_security_group_id    = module.networking.database_security_group_id
  cache_security_group_id       = module.networking.cache_security_group_id
  
  # Aurora Configuration
  master_username         = var.db_master_username
  master_password         = var.db_master_password
  aurora_instance_count   = var.aurora_instance_count
  aurora_max_capacity     = var.aurora_max_capacity
  aurora_min_capacity     = var.aurora_min_capacity
  
  # Redis Configuration
  redis_auth_token        = var.redis_auth_token
  redis_num_cache_nodes   = var.redis_num_cache_nodes
  
  log_retention_days      = var.log_retention_days

  tags = local.common_tags

  depends_on = [module.security, module.networking]
}

# Lambda Module - Agent Actions and Data Processors
module "lambda" {
  source = "./modules/lambda"

  project_name              = var.project_name
  environment               = var.environment
  lambda_zip_path           = var.lambda_zip_path
  data_processor_zip_path   = var.data_processor_zip_path
  
  dynamodb_table_arns = [
    module.databases.dynamodb_agent_state_table_arn,
    module.databases.dynamodb_knowledge_cache_table_arn
  ]
  dynamodb_table_name = module.databases.dynamodb_agent_state_table_name
  
  s3_bucket_arns = [
    module.data_foundation.data_lake_bucket_arn,
    module.data_foundation.knowledge_base_bucket_arn
  ]
  s3_bucket_name = module.data_foundation.data_lake_bucket_name
  
  rds_cluster_arns = [module.databases.aurora_cluster_arn]
  rds_cluster_arn  = module.databases.aurora_cluster_arn
  
  secrets_manager_arns = [module.databases.db_credentials_secret_arn]
  
  kms_key_arn        = module.security.kms_key_arn
  # Removed bedrock_agent_arn to break circular dependency
  # Lambda permission will be added separately after agent creation
  
  athena_database       = module.data_foundation.glue_database_name
  athena_output_bucket  = module.data_foundation.athena_results_bucket_name
  glue_database         = module.data_foundation.glue_database_name
  s3_output_path        = "s3://${module.data_foundation.data_lake_bucket_name}/processed/"
  
  vpc_config = {
    subnet_ids         = module.networking.private_subnet_ids
    security_group_ids = [module.networking.lambda_security_group_id]
  }
  
  log_retention_days = var.log_retention_days

  tags = local.common_tags

  depends_on = [module.databases, module.data_foundation, module.networking]
}

# Agent Core Module - Bedrock Agent with Action Groups
module "agent_core" {
  source = "./modules/agent-core"

  project_name              = var.project_name
  environment               = var.environment
  aws_region                = var.aws_region
  foundation_model          = var.foundation_model
  agent_instruction         = var.agent_instruction
  knowledge_base_bucket_arn = module.data_foundation.knowledge_base_bucket_arn
  action_lambda_arn         = module.lambda.agent_actions_function_arn
  action_schema_bucket      = module.data_foundation.knowledge_base_bucket_name
  action_schema_key         = "schemas/action-group-schema.json"
  kms_key_id                = module.security.kms_key_id
  log_retention_days        = var.log_retention_days

  tags = local.common_tags

  depends_on = [module.lambda, module.data_foundation]
}

# Lambda Permission for Bedrock Agent (created after agent to avoid circular dependency)
resource "aws_lambda_permission" "bedrock_invoke_agent" {
  statement_id  = "AllowBedrockAgentInvoke"
  action        = "lambda:InvokeFunction"
  function_name = module.lambda.agent_actions_function_name
  principal     = "bedrock.amazonaws.com"
  source_arn    = module.agent_core.agent_arn
  
  depends_on = [module.agent_core, module.lambda]
}
