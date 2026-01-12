"""
Data Processor Lambda Function
Handles ETL operations for the data lake
"""

import json
import os
import boto3
from datetime import datetime

s3 = boto3.client('s3')
glue = boto3.client('glue')

def handler(event, context):
    """Main Lambda handler for data processing"""
    print(f"Received event: {json.dumps(event)}")
    
    try:
        # Get environment variables
        environment = os.environ.get('ENVIRONMENT', 'dev')
        glue_database = os.environ.get('GLUE_DATABASE', '')
        s3_output_path = os.environ.get('S3_OUTPUT_PATH', '')
        
        # Process S3 event if present
        if 'Records' in event:
            for record in event['Records']:
                if 's3' in record:
                    bucket = record['s3']['bucket']['name']
                    key = record['s3']['object']['key']
                    
                    print(f"Processing file: s3://{bucket}/{key}")
                    
                    # Add your data processing logic here
                    # Example: Read, transform, and write data
                    
        return {
            'statusCode': 200,
            'body': json.dumps({
                'message': 'Data processing completed successfully',
                'timestamp': datetime.utcnow().isoformat()
            })
        }
        
    except Exception as e:
        print(f"Error: {str(e)}")
        return {
            'statusCode': 500,
            'body': json.dumps({
                'error': str(e)
            })
        }
