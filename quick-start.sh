#!/bin/bash

# ============================================================================
# Quick Start Script - AWS Agentic AI Platform
# ============================================================================

set -e

echo "🚀 AWS Agentic AI Platform - Quick Start"
echo "=========================================="
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check prerequisites
echo "📋 Checking prerequisites..."

# Check AWS CLI
if ! command -v aws &> /dev/null; then
    echo -e "${RED}❌ AWS CLI not found. Please install it first.${NC}"
    exit 1
fi
echo -e "${GREEN}✅ AWS CLI found${NC}"

# Check Terraform
if ! command -v terraform &> /dev/null; then
    echo -e "${RED}❌ Terraform not found. Please install it first.${NC}"
    exit 1
fi
echo -e "${GREEN}✅ Terraform found${NC}"

# Check Python
if ! command -v python3 &> /dev/null; then
    echo -e "${RED}❌ Python 3 not found. Please install it first.${NC}"
    exit 1
fi
echo -e "${GREEN}✅ Python 3 found${NC}"

echo ""

# Get environment
echo "🌍 Select environment:"
echo "1) dev"
echo "2) staging"
echo "3) prod"
read -p "Enter choice [1-3]: " env_choice

case $env_choice in
    1) ENVIRONMENT="dev" ;;
    2) ENVIRONMENT="staging" ;;
    3) ENVIRONMENT="prod" ;;
    *) echo -e "${RED}Invalid choice${NC}"; exit 1 ;;
esac

echo -e "${GREEN}Selected environment: $ENVIRONMENT${NC}"
echo ""

# Get AWS region
read -p "Enter AWS region [us-east-1]: " AWS_REGION
AWS_REGION=${AWS_REGION:-us-east-1}
echo -e "${GREEN}Using region: $AWS_REGION${NC}"
echo ""

# Get credentials
echo "🔐 Database credentials (will be stored securely)"
read -p "Enter database master username [admin]: " DB_USERNAME
DB_USERNAME=${DB_USERNAME:-admin}

read -sp "Enter database master password: " DB_PASSWORD
echo ""

read -sp "Enter Redis auth token: " REDIS_TOKEN
echo ""
echo ""

# Export variables
export TF_VAR_db_master_username="$DB_USERNAME"
export TF_VAR_db_master_password="$DB_PASSWORD"
export TF_VAR_redis_auth_token="$REDIS_TOKEN"
export TF_VAR_aws_region="$AWS_REGION"
export TF_VAR_environment="$ENVIRONMENT"

# Create Lambda deployment package
echo "📦 Creating Lambda deployment package..."
cd lambda-functions/agent-actions

if [ ! -f "deployment.zip" ]; then
    echo "Installing dependencies..."
    pip3 install -r requirements.txt -t . --quiet
    echo "Creating zip file..."
    zip -r deployment.zip . -x "*.pyc" -x "__pycache__/*" > /dev/null
    echo -e "${GREEN}✅ Lambda package created${NC}"
else
    echo -e "${YELLOW}⚠️  deployment.zip already exists, skipping${NC}"
fi

cd ../..

# Create data processor package (placeholder)
cd lambda-functions/data-processors
if [ ! -f "deployment.zip" ]; then
    echo "print('Data processor placeholder')" > processor.py
    zip deployment.zip processor.py > /dev/null
    echo -e "${GREEN}✅ Data processor package created${NC}"
fi
cd ../..

# Initialize Terraform
echo ""
echo "🔧 Initializing Terraform..."
cd terraform

if [ ! -d ".terraform" ]; then
    terraform init
    echo -e "${GREEN}✅ Terraform initialized${NC}"
else
    echo -e "${YELLOW}⚠️  Terraform already initialized${NC}"
fi

# Validate configuration
echo ""
echo "✅ Validating Terraform configuration..."
terraform validate
echo -e "${GREEN}✅ Configuration valid${NC}"

# Plan deployment
echo ""
echo "📝 Creating deployment plan..."
terraform plan -var-file="environments/$ENVIRONMENT/terraform.tfvars" -out=tfplan

echo ""
echo "🎯 Deployment plan created. Review the plan above."
read -p "Do you want to proceed with deployment? (yes/no): " PROCEED

if [ "$PROCEED" != "yes" ]; then
    echo -e "${YELLOW}Deployment cancelled${NC}"
    rm -f tfplan
    exit 0
fi

# Apply deployment
echo ""
echo "🚀 Deploying infrastructure..."
terraform apply tfplan

# Save outputs
echo ""
echo "💾 Saving outputs..."
terraform output > ../outputs.txt
terraform output -json > ../outputs.json

echo ""
echo -e "${GREEN}✅ Deployment completed successfully!${NC}"
echo ""

# Display important outputs
echo "📊 Important Information:"
echo "========================"
AGENT_ID=$(terraform output -raw agent_id 2>/dev/null || echo "N/A")
VPC_ID=$(terraform output -raw vpc_id 2>/dev/null || echo "N/A")
DATA_LAKE=$(terraform output -raw data_lake_bucket 2>/dev/null || echo "N/A")

echo "Agent ID: $AGENT_ID"
echo "VPC ID: $VPC_ID"
echo "Data Lake Bucket: $DATA_LAKE"
echo ""

# Upload action group schema
if [ "$DATA_LAKE" != "N/A" ]; then
    echo "📤 Uploading action group schema..."
    KNOWLEDGE_BUCKET=$(terraform output -raw knowledge_base_bucket 2>/dev/null)
    
    if [ -n "$KNOWLEDGE_BUCKET" ]; then
        aws s3 cp ../agent-schemas/action-groups/action-group-schema.json \
            s3://$KNOWLEDGE_BUCKET/schemas/action-group-schema.json \
            --region $AWS_REGION
        echo -e "${GREEN}✅ Schema uploaded${NC}"
    fi
fi

echo ""
echo "📚 Next Steps:"
echo "=============="
echo "1. Review outputs in outputs.txt"
echo "2. Upload sample data to data lake"
echo "3. Run Glue crawler to catalog data"
echo "4. Test the agent via AWS Console or CLI"
echo "5. Configure CloudWatch alarms"
echo ""
echo "📖 Documentation:"
echo "  - Architecture: docs/ARCHITECTURE.md"
echo "  - Deployment: docs/DEPLOYMENT.md"
echo ""
echo -e "${GREEN}🎉 Setup complete! Your Agentic AI Platform is ready.${NC}"
