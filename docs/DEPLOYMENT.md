# Deployment Guide - AWS Agentic AI Platform

## 📋 Prerequisites

### 1. AWS Account Setup
- AWS Account with appropriate permissions
- AWS CLI configured with credentials
- Bedrock model access enabled (Claude 3 Sonnet)
- Sufficient service quotas for:
  - VPC (1)
  - NAT Gateways (2-3)
  - RDS Aurora instances (1-2)
  - ElastiCache nodes (1-3)
  - Lambda functions (2+)

### 2. Tools Required
```bash
# Terraform
terraform --version  # >= 1.5.0

# AWS CLI
aws --version  # >= 2.0

# Python (for Lambda functions)
python --version  # >= 3.11
```

### 3. Enable Bedrock Model Access
```bash
# Navigate to AWS Console > Bedrock > Model access
# Enable access to: Anthropic Claude 3 Sonnet
```

## 🚀 Deployment Steps

### Step 1: Clone and Setup

```bash
# Navigate to project directory
cd AWS-Agentic-AI-Platform

# Create Lambda deployment packages
cd lambda-functions/agent-actions
pip install -r requirements.txt -t .
zip -r deployment.zip .
cd ../..

# Upload action group schema to S3 (will be created by Terraform)
# This will be done after initial deployment
```

### Step 2: Configure Backend (Optional but Recommended)

```bash
# Create S3 bucket for Terraform state
aws s3 mb s3://agentic-ai-platform-terraform-state --region us-east-1

# Enable versioning
aws s3api put-bucket-versioning \
  --bucket agentic-ai-platform-terraform-state \
  --versioning-configuration Status=Enabled

# Create DynamoDB table for state locking
aws dynamodb create-table \
  --table-name agentic-ai-platform-terraform-lock \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region us-east-1

# Update backend.tf with your bucket and table names
```

### Step 3: Set Environment Variables

```bash
# Export sensitive variables
export TF_VAR_db_master_username="admin"
export TF_VAR_db_master_password="YourSecurePassword123!"
export TF_VAR_redis_auth_token="YourRedisToken123!"

# Or use AWS Secrets Manager (recommended for production)
```

### Step 4: Initialize Terraform

```bash
cd terraform

# Initialize Terraform
terraform init

# Validate configuration
terraform validate

# Format code
terraform fmt -recursive
```

### Step 5: Deploy Development Environment

```bash
# Plan deployment
terraform plan -var-file="environments/dev/terraform.tfvars"

# Apply deployment
terraform apply -var-file="environments/dev/terraform.tfvars" -auto-approve

# Save outputs
terraform output > outputs.txt
```

### Step 6: Upload Action Group Schema

```bash
# Get knowledge base bucket name from outputs
KNOWLEDGE_BUCKET=$(terraform output -raw knowledge_base_bucket)

# Upload schema
aws s3 cp ../agent-schemas/action-groups/action-group-schema.json \
  s3://$KNOWLEDGE_BUCKET/schemas/action-group-schema.json
```

### Step 7: Test the Agent

```bash
# Get agent ID
AGENT_ID=$(terraform output -raw agent_id)
AGENT_ALIAS_ID=$(terraform output -raw agent_alias_id)

# Test via AWS CLI
aws bedrock-agent-runtime invoke-agent \
  --agent-id $AGENT_ID \
  --agent-alias-id $AGENT_ALIAS_ID \
  --session-id "test-session-1" \
  --input-text "Query the database for recent transactions" \
  --region us-east-1
```

## 🔧 Post-Deployment Configuration

### 1. Upload Sample Data to Data Lake

```bash
DATA_LAKE_BUCKET=$(terraform output -raw data_lake_bucket)

# Create sample data structure
aws s3 cp sample-data/ s3://$DATA_LAKE_BUCKET/raw/ --recursive
```

### 2. Run Glue Crawler

```bash
GLUE_CRAWLER=$(terraform output -raw glue_crawler_name)

# Start crawler
aws glue start-crawler --name $GLUE_CRAWLER

# Check status
aws glue get-crawler --name $GLUE_CRAWLER
```

### 3. Configure CloudWatch Alarms

```bash
# Create alarms for Lambda errors
aws cloudwatch put-metric-alarm \
  --alarm-name agent-actions-errors \
  --alarm-description "Alert on Lambda errors" \
  --metric-name Errors \
  --namespace AWS/Lambda \
  --statistic Sum \
  --period 300 \
  --evaluation-periods 1 \
  --threshold 5 \
  --comparison-operator GreaterThanThreshold
```

## 🌍 Multi-Environment Deployment

### Deploy to Staging

```bash
terraform workspace new staging
terraform apply -var-file="environments/staging/terraform.tfvars"
```

### Deploy to Production

```bash
terraform workspace new prod
terraform apply -var-file="environments/prod/terraform.tfvars"
```

## 🔐 Security Best Practices

### 1. Rotate Credentials

```bash
# Rotate database password
aws secretsmanager rotate-secret \
  --secret-id agentic-ai-platform-dev-db-credentials

# Rotate Redis auth token
# Update in Secrets Manager and apply Terraform
```

### 2. Enable MFA Delete on S3

```bash
aws s3api put-bucket-versioning \
  --bucket $DATA_LAKE_BUCKET \
  --versioning-configuration Status=Enabled,MFADelete=Enabled \
  --mfa "arn:aws:iam::ACCOUNT:mfa/root-account-mfa-device XXXXXX"
```

### 3. Review IAM Policies

```bash
# Use IAM Access Analyzer
aws accessanalyzer create-analyzer \
  --analyzer-name agentic-ai-analyzer \
  --type ACCOUNT
```

## 📊 Monitoring and Logging

### View Agent Logs

```bash
# CloudWatch Logs
aws logs tail /aws/bedrock/agent/agentic-ai-platform-dev --follow

# Lambda logs
aws logs tail /aws/lambda/agentic-ai-platform-dev-agent-actions --follow
```

### Query CloudTrail

```bash
# Recent API calls
aws cloudtrail lookup-events \
  --lookup-attributes AttributeKey=ResourceType,AttributeValue=AWS::Bedrock::Agent \
  --max-results 10
```

## 🧹 Cleanup

### Destroy Development Environment

```bash
# Destroy resources
terraform destroy -var-file="environments/dev/terraform.tfvars" -auto-approve

# Delete S3 buckets (if needed)
aws s3 rb s3://$DATA_LAKE_BUCKET --force
aws s3 rb s3://$KNOWLEDGE_BUCKET --force
```

## 🐛 Troubleshooting

### Issue: Bedrock Agent Creation Fails

**Solution:**
```bash
# Check Bedrock model access
aws bedrock list-foundation-models --region us-east-1

# Verify IAM permissions
aws iam simulate-principal-policy \
  --policy-source-arn $(aws sts get-caller-identity --query Arn --output text) \
  --action-names bedrock:CreateAgent
```

### Issue: Lambda Function Timeout

**Solution:**
- Increase timeout in `terraform/modules/lambda/variables.tf`
- Check VPC configuration and NAT Gateway
- Review CloudWatch Logs for errors

### Issue: Aurora Connection Timeout

**Solution:**
```bash
# Verify security group rules
aws ec2 describe-security-groups --group-ids $DB_SG_ID

# Test connectivity from Lambda
# Add test code in Lambda function
```

## 📚 Additional Resources

- [AWS Bedrock Documentation](https://docs.aws.amazon.com/bedrock/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS Lake Formation Guide](https://docs.aws.amazon.com/lake-formation/)
- [Amazon Aurora Best Practices](https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/Aurora.BestPractices.html)

## 💡 Tips

1. **Start Small**: Deploy to dev first, test thoroughly
2. **Use Workspaces**: Separate state for each environment
3. **Automate**: Create CI/CD pipeline for deployments
4. **Monitor Costs**: Set up AWS Budgets and Cost Anomaly Detection
5. **Document**: Keep architecture diagrams updated

---

**Need Help?** Check the troubleshooting section or review CloudWatch Logs for detailed error messages.
