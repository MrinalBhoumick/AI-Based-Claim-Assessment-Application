variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "lambda_zip_path" {
  description = "Path to Lambda deployment package"
  type        = string
}

variable "data_processor_zip_path" {
  description = "Path to data processor Lambda package"
  type        = string
}

variable "timeout" {
  description = "Lambda timeout in seconds"
  type        = number
  default     = 60
}

variable "memory_size" {
  description = "Lambda memory size in MB"
  type        = number
  default     = 512
}

variable "dynamodb_table_arns" {
  description = "List of DynamoDB table ARNs"
  type        = list(string)
  default     = []
}

variable "dynamodb_table_name" {
  description = "DynamoDB table name for agent state"
  type        = string
}

variable "s3_bucket_arns" {
  description = "List of S3 bucket ARNs"
  type        = list(string)
  default     = []
}

variable "s3_bucket_name" {
  description = "S3 bucket name for data storage"
  type        = string
}

variable "rds_cluster_arns" {
  description = "List of RDS cluster ARNs"
  type        = list(string)
  default     = []
}

variable "rds_cluster_arn" {
  description = "RDS cluster ARN"
  type        = string
  default     = ""
}

variable "secrets_manager_arns" {
  description = "List of Secrets Manager ARNs"
  type        = list(string)
  default     = []
}

variable "kms_key_arn" {
  description = "KMS key ARN for encryption"
  type        = string
}

variable "bedrock_agent_arn" {
  description = "Bedrock agent ARN"
  type        = string
  default     = ""
}

variable "athena_database" {
  description = "Athena database name"
  type        = string
  default     = ""
}

variable "athena_output_bucket" {
  description = "S3 bucket for Athena query results"
  type        = string
  default     = ""
}

variable "glue_database" {
  description = "Glue database name"
  type        = string
  default     = ""
}

variable "s3_output_path" {
  description = "S3 output path for processed data"
  type        = string
  default     = ""
}

variable "vpc_config" {
  description = "VPC configuration for Lambda"
  type = object({
    subnet_ids         = list(string)
    security_group_ids = list(string)
  })
  default = null
}

variable "environment_variables" {
  description = "Additional environment variables"
  type        = map(string)
  default     = {}
}

variable "log_retention_days" {
  description = "CloudWatch log retention days"
  type        = number
  default     = 30
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default     = {}
}
