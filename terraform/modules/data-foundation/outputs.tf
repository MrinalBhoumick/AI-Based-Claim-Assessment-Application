output "data_lake_bucket_name" {
  description = "Data lake S3 bucket name"
  value       = aws_s3_bucket.data_lake.bucket
}

output "data_lake_bucket_arn" {
  description = "Data lake S3 bucket ARN"
  value       = aws_s3_bucket.data_lake.arn
}

output "knowledge_base_bucket_name" {
  description = "Knowledge base S3 bucket name"
  value       = aws_s3_bucket.knowledge_base.bucket
}

output "knowledge_base_bucket_arn" {
  description = "Knowledge base S3 bucket ARN"
  value       = aws_s3_bucket.knowledge_base.arn
}

output "athena_results_bucket_name" {
  description = "Athena results S3 bucket name"
  value       = aws_s3_bucket.athena_results.bucket
}

output "glue_database_name" {
  description = "Glue catalog database name"
  value       = aws_glue_catalog_database.main.name
}

output "glue_crawler_name" {
  description = "Glue crawler name"
  value       = aws_glue_crawler.data_lake.name
}

output "athena_workgroup_name" {
  description = "Athena workgroup name"
  value       = aws_athena_workgroup.main.name
}
