# ============================================================================
# Terraform Backend Configuration
# Store state in S3 with DynamoDB locking
# ============================================================================

# COMMENTED OUT - Using local backend for initial setup
# Uncomment and configure after creating S3 bucket and DynamoDB table

# terraform {
#   backend "s3" {
#     bucket         = "agentic-ai-platform-terraform-state"  # Update with your bucket name
#     key            = "terraform.tfstate"
#     region         = "us-east-1"
#     encrypt        = true
#     dynamodb_table = "agentic-ai-platform-terraform-lock"   # Update with your table name
#     kms_key_id     = "alias/terraform-state-key"            # Update with your KMS key
#   }
# }

# Note: Create the S3 bucket and DynamoDB table manually before running terraform init
# Or use the backend setup script in scripts/setup-backend.sh
