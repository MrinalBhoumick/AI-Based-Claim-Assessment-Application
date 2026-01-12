output "agent_actions_function_arn" {
  description = "ARN of agent actions Lambda function"
  value       = aws_lambda_function.agent_actions.arn
}

output "agent_actions_function_name" {
  description = "Name of agent actions Lambda function"
  value       = aws_lambda_function.agent_actions.function_name
}

output "data_processor_function_arn" {
  description = "ARN of data processor Lambda function"
  value       = aws_lambda_function.data_processor.arn
}

output "lambda_role_arn" {
  description = "IAM role ARN for Lambda functions"
  value       = aws_iam_role.lambda_role.arn
}
