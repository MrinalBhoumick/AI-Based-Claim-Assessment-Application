output "agent_id" {
  description = "Bedrock Agent ID"
  value       = aws_bedrockagent_agent.main.agent_id
}

output "agent_arn" {
  description = "Bedrock Agent ARN"
  value       = aws_bedrockagent_agent.main.agent_arn
}

output "agent_alias_id" {
  description = "Agent alias ID"
  value       = aws_bedrockagent_agent_alias.production.agent_alias_id
}

output "agent_alias_arn" {
  description = "Agent alias ARN"
  value       = aws_bedrockagent_agent_alias.production.agent_alias_arn
}

output "agent_role_arn" {
  description = "IAM role ARN for Bedrock agent"
  value       = aws_iam_role.bedrock_agent_role.arn
}

# Action group output commented out - add manually via console
# output "action_group_id" {
#   description = "Action group ID"
#   value       = aws_bedrockagent_agent_action_group.main.action_group_id
# }

output "log_group_name" {
  description = "CloudWatch log group name"
  value       = aws_cloudwatch_log_group.agent_logs.name
}
