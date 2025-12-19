import json
import os
from datetime import datetime
import boto3
from botocore.exceptions import ClientError

dynamodb = boto3.resource('dynamodb')

def lambda_handler(event, context):
    try:
        
        body = json.loads(event.get('body', '{}'))
        
        
        required_fields = ['farmerId', 'cropType', 'soilType', 'waterAvailability', 
                         'growthStage', 'country', 'region']
        
        
            if field not in body:
                return {
                    "statusCode": 400,
                    "headers": {
                        "Content-Type": "application/json",
                        "Access-Control-Allow-Origin": "*",
                        "Access-Control-Allow-Headers": "Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token",
                        "Access-Control-Allow-Methods": "POST,OPTIONS"
                    },
                    "body": json.dumps({"error": f"Missing required field: {field}"})
                }
            
            
            field_value = body[field]
            if field_value is None or (isinstance(field_value, str) and field_value.strip() == ''):
                return {
                    "statusCode": 400,
                    "headers": {
                        "Content-Type": "application/json",
                        "Access-Control-Allow-Origin": "*",
                        "Access-Control-Allow-Headers": "Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token",
                        "Access-Control-Allow-Methods": "POST,OPTIONS"
                    },
                    "body": json.dumps({"error": f"Field '{field}' cannot be empty"})
                }
        
       
        table_name = os.environ.get('CROP_DETAILS_TABLE_NAME', 'CropDetailsTable')
        table = dynamodb.Table(table_name)
        
        
        item = {
            'farmerId': body['farmerId'],
            'cropType': body['cropType'],
            'soilType': body['soilType'],
            'waterAvailability': body['waterAvailability'],
            'growthStage': body['growthStage'],
            'country': body['country'],
            'region': body['region'],
            'createdAt': datetime.utcnow().isoformat() + 'Z'
        }
        
        
        if 'additionalNotes' in body and body['additionalNotes']:
            item['additionalNotes'] = body['additionalNotes']
        
        
        table.put_item(Item=item)
        
        return {
            "statusCode": 200,
            "headers": {
                "Content-Type": "application/json",
                "Access-Control-Allow-Origin": "*",
                "Access-Control-Allow-Headers": "Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token",
                "Access-Control-Allow-Methods": "POST,OPTIONS"
            },
            "body": json.dumps({"message": "Crop details added successfully", "farmerId": body['farmerId']})
        }
        
    except json.JSONDecodeError:
        return {
            "statusCode": 400,
            "headers": {
                "Content-Type": "application/json",
                "Access-Control-Allow-Origin": "*",
                "Access-Control-Allow-Headers": "Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token",
                "Access-Control-Allow-Methods": "POST,OPTIONS"
            },
            "body": json.dumps({"error": "Invalid JSON in request body"})
        }
    except ClientError as e:
        return {
            "statusCode": 500,
            "headers": {
                "Content-Type": "application/json",
                "Access-Control-Allow-Origin": "*",
                "Access-Control-Allow-Headers": "Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token",
                "Access-Control-Allow-Methods": "POST,OPTIONS"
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
                "Access-Control-Allow-Methods": "POST,OPTIONS"
            },
            "body": json.dumps({"error": f"Internal server error: {str(e)}"})
        }
