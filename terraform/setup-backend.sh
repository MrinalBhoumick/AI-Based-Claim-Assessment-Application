#!/bin/bash

# ============================================================================
# Setup Terraform Backend - S3 Bucket and DynamoDB Table
# ============================================================================

set -e

echo "🔧 Setting up Terraform Backend..."
echo ""

# Configuration
BUCKET_NAME="agentic-ai-platform-terraform-state"
DYNAMODB_TABLE="agentic-ai-platform-terraform-lock"
REGION="us-east-1"
KMS_ALIAS="alias/terraform-state-key"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Create S3 bucket
echo "📦 Creating S3 bucket: $BUCKET_NAME"
aws s3api create-bucket \
    --bucket $BUCKET_NAME \
    --region $REGION \
    2>/dev/null || echo -e "${YELLOW}Bucket may already exist${NC}"

# Enable versioning
echo "🔄 Enabling versioning..."
aws s3api put-bucket-versioning \
    --bucket $BUCKET_NAME \
    --versioning-configuration Status=Enabled \
    --region $REGION

# Enable encryption
echo "🔐 Enabling encryption..."
aws s3api put-bucket-encryption \
    --bucket $BUCKET_NAME \
    --server-side-encryption-configuration '{
        "Rules": [{
            "ApplyServerSideEncryptionByDefault": {
                "SSEAlgorithm": "AES256"
            }
        }]
    }' \
    --region $REGION

# Block public access
echo "🚫 Blocking public access..."
aws s3api put-public-access-block \
    --bucket $BUCKET_NAME \
    --public-access-block-configuration \
        "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true" \
    --region $REGION

# Create DynamoDB table
echo "📊 Creating DynamoDB table: $DYNAMODB_TABLE"
aws dynamodb create-table \
    --table-name $DYNAMODB_TABLE \
    --attribute-definitions AttributeName=LockID,AttributeType=S \
    --key-schema AttributeName=LockID,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST \
    --region $REGION \
    2>/dev/null || echo -e "${YELLOW}Table may already exist${NC}"

echo ""
echo -e "${GREEN}✅ Backend setup complete!${NC}"
echo ""
echo "Backend Configuration:"
echo "  Bucket: $BUCKET_NAME"
echo "  DynamoDB Table: $DYNAMODB_TABLE"
echo "  Region: $REGION"
echo ""
echo "Now uncomment the backend block in backend.tf and run 'terraform init'"
