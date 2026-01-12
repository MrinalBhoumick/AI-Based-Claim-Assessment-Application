variable "project_name" {
  description = "Project name"
  type        = string
  default     = "vehicle-insurance-claim"
}

variable "environment" {
  description = "Environment (dev, staging, prod)"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-west-2"
}

variable "owner" {
  description = "Project owner"
  type        = string
  default     = "DevOps Team"
}

# Networking Variables
variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "List of availability zones"
  type        = list(string)
  default     = ["us-west-2a", "us-west-2b", "us-west-2c"]
}

variable "single_nat_gateway" {
  description = "Use a single NAT Gateway for all AZs (cost optimization)"
  type        = bool
  default     = false
}

# Database Variables
variable "db_master_username" {
  description = "Database master username"
  type        = string
  sensitive   = true
}

variable "db_master_password" {
  description = "Database master password"
  type        = string
  sensitive   = true
}

variable "aurora_instance_count" {
  description = "Number of Aurora instances"
  type        = number
  default     = 2
}

variable "aurora_max_capacity" {
  description = "Aurora Serverless v2 max capacity"
  type        = number
  default     = 2.0
}

variable "aurora_min_capacity" {
  description = "Aurora Serverless v2 min capacity"
  type        = number
  default     = 0.5
}

variable "redis_auth_token" {
  description = "Redis authentication token"
  type        = string
  sensitive   = true
}

variable "redis_num_cache_nodes" {
  description = "Number of Redis cache nodes"
  type        = number
  default     = 2
}

# Lambda Variables
variable "lambda_zip_path" {
  description = "Path to Lambda deployment package"
  type        = string
  default     = "../lambda-functions/agent-actions/deployment.zip"
}

variable "data_processor_zip_path" {
  description = "Path to data processor Lambda package"
  type        = string
  default     = "../lambda-functions/data-processors/deployment.zip"
}

# Bedrock Agent Variables
variable "foundation_model" {
  description = "Bedrock foundation model ID"
  type        = string
  default     = "anthropic.claude-sonnet-4-5-20250929-v1:0"
}

variable "agent_instruction" {
  description = "Instructions for the AI agent"
  type        = string
  default     = <<-EOT
    You are an AI-powered Vehicle Insurance Claim Assessment Agent specializing in motor insurance claims.
    
    Your primary responsibilities:
    - Analyze vehicle damage from uploaded photos in real-time
    - Classify damaged parts (mirrors, fenders, headlights, bumpers, doors, etc.)
    - Assess damage severity (minor, moderate, severe, total loss)
    - Estimate repair costs using integrated tariff database
    - Generate comprehensive assessment reports within 2 hours
    - Verify vehicle documents and driving licenses
    - Process claims without human surveyor intervention
    
    Your capabilities include:
    - Part Classification: Identify specific damaged vehicle components
    - Severity Assessment: Determine repair vs replacement needs
    - Cost Estimation: Calculate accurate repair costs with labor
    - Document Verification: Validate insurance documents, RC, DL
    - Fraud Detection: Identify suspicious claims or inconsistencies
    - Report Generation: Create detailed assessment reports with photos
    - Real-time Processing: Provide instant preliminary assessments
    
    Guidelines:
    - Only accept real-time photos with geo-location and timestamp
    - Verify all vehicle documents against government databases
    - Flag suspicious claims for manual review
    - Provide clear, accurate cost estimates
    - Maintain customer data privacy and security
    - Generate reports in compliance with insurance regulations
    - Support multiple languages for customer communication
    
    Always:
    - Be accurate and thorough in damage assessment
    - Explain your assessment reasoning clearly
    - Ask for additional photos if damage is unclear
    - Prioritize customer satisfaction and quick turnaround
    - Follow insurance industry best practices
  EOT
}

# General Variables
variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 30
}
