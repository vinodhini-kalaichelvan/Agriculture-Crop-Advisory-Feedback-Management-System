import json
import os
import boto3
from botocore.exceptions import ClientError

dynamodb = boto3.resource('dynamodb')

def lambda_handler(event, context):
    try:
        # Get table name from environment variable
        feedback_table_name = os.environ.get('FEEDBACK_TABLE_NAME', 'FeedbackTable')
        feedback_table = dynamodb.Table(feedback_table_name)
        
        # Scan FeedbackTable
        response = feedback_table.scan()
        
        # Format feedback items
        feedback_list = []
        for item in response.get('Items', []):
            feedback_item = {
                'feedbackText': item.get('feedbackText', ''),
                'sentiment': item.get('sentiment', 'UNKNOWN'),
                'country': item.get('country', ''),
                'region': item.get('region', ''),
                'createdAt': item.get('createdAt', '')
            }
            
            # Add optional fields if present
            if 'cropType' in item:
                feedback_item['cropType'] = item['cropType']
            
            if 'farmerId' in item:
                feedback_item['farmerId'] = item['farmerId']
            
            feedback_list.append(feedback_item)
        
        # Handle pagination if there are more items
        while 'LastEvaluatedKey' in response:
            response = feedback_table.scan(ExclusiveStartKey=response['LastEvaluatedKey'])
            for item in response.get('Items', []):
                feedback_item = {
                    'feedbackText': item.get('feedbackText', ''),
                    'sentiment': item.get('sentiment', 'UNKNOWN'),
                    'country': item.get('country', ''),
                    'region': item.get('region', ''),
                    'createdAt': item.get('createdAt', '')
                }
                
                if 'cropType' in item:
                    feedback_item['cropType'] = item['cropType']
                
                if 'farmerId' in item:
                    feedback_item['farmerId'] = item['farmerId']
                
                feedback_list.append(feedback_item)
        
        return {
            "statusCode": 200,
            "headers": {
                "Content-Type": "application/json",
                "Access-Control-Allow-Origin": "*",
                "Access-Control-Allow-Headers": "Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token",
                "Access-Control-Allow-Methods": "GET,OPTIONS"
            },
            "body": json.dumps({
                "feedback": feedback_list,
                "count": len(feedback_list)
            })
        }
        
    except ClientError as e:
        return {
            "statusCode": 500,
            "headers": {
                "Content-Type": "application/json",
                "Access-Control-Allow-Origin": "*",
                "Access-Control-Allow-Headers": "Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token",
                "Access-Control-Allow-Methods": "GET,OPTIONS"
            },
            "body": json.dumps({"error": f"DynamoDB error: {str(e)}"})
        }
    except Exception as e:
        return {
            "statusCode": 500,
            "headers": {
                "Content-Type": "application/json",
                "Access-Control-Allow-Origin": "*",
                "Access-Control-Allow-Headers": "Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token",
                "Access-Control-Allow-Methods": "GET,OPTIONS"
            },
            "body": json.dumps({"error": f"Internal server error: {str(e)}"})
        }
