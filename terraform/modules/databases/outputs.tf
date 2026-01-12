output "dynamodb_agent_state_table_name" {
  description = "DynamoDB agent state table name"
  value       = aws_dynamodb_table.agent_state.name
}

output "dynamodb_agent_state_table_arn" {
  description = "DynamoDB agent state table ARN"
  value       = aws_dynamodb_table.agent_state.arn
}

output "dynamodb_knowledge_cache_table_name" {
  description = "DynamoDB knowledge cache table name"
  value       = aws_dynamodb_table.knowledge_cache.name
}

output "dynamodb_knowledge_cache_table_arn" {
  description = "DynamoDB knowledge cache table ARN"
  value       = aws_dynamodb_table.knowledge_cache.arn
}

output "aurora_cluster_endpoint" {
  description = "Aurora cluster endpoint"
  value       = aws_rds_cluster.aurora.endpoint
}

output "aurora_cluster_reader_endpoint" {
  description = "Aurora cluster reader endpoint"
  value       = aws_rds_cluster.aurora.reader_endpoint
}

output "aurora_cluster_arn" {
  description = "Aurora cluster ARN"
  value       = aws_rds_cluster.aurora.arn
}

output "aurora_cluster_id" {
  description = "Aurora cluster ID"
  value       = aws_rds_cluster.aurora.id
}

output "redis_primary_endpoint" {
  description = "Redis primary endpoint"
  value       = aws_elasticache_replication_group.redis.primary_endpoint_address
}

output "redis_reader_endpoint" {
  description = "Redis reader endpoint"
  value       = aws_elasticache_replication_group.redis.reader_endpoint_address
}

output "redis_configuration_endpoint" {
  description = "Redis configuration endpoint"
  value       = aws_elasticache_replication_group.redis.configuration_endpoint_address
}

output "db_credentials_secret_arn" {
  description = "Secrets Manager ARN for database credentials"
  value       = aws_secretsmanager_secret.db_credentials.arn
}
