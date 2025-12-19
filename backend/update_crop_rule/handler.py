import json
import os
from datetime import datetime
import boto3
from botocore.exceptions import ClientError

dynamodb = boto3.resource('dynamodb')

def lambda_handler(event, context):
    try:
       
        body = json.loads(event.get('body', '{}'))
        
        
        if 'cropType' not in body:
            return {
                "statusCode": 400,
                "headers": {
                    "Content-Type": "application/json",
                    "Access-Control-Allow-Origin": "*",
                    "Access-Control-Allow-Headers": "Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token",
                    "Access-Control-Allow-Methods": "PUT,OPTIONS"
                },
                "body": json.dumps({"error": "Missing required field: cropType"})
            }
        
        
        advisory_rules_table_name = os.environ.get('ADVISORY_RULES_TABLE_NAME', 'AdvisoryRulesTable')
        advisory_rules_table = dynamodb.Table(advisory_rules_table_name)
        
        
        item = {
            'cropType': body['cropType'],
            'updatedAt': datetime.utcnow().isoformat() + 'Z'
        }
        
        
        if 'preferredSoil' in body:
            item['preferredSoil'] = body['preferredSoil']
        
        if 'waterRecommendation' in body:
            item['waterRecommendation'] = body['waterRecommendation']
        
        if 'growthStageAdvice' in body:
            item['growthStageAdvice'] = body['growthStageAdvice']
        
        if 'fertilizerAdvice' in body:
            item['fertilizerAdvice'] = body['fertilizerAdvice']
        
        if 'generalTips' in body:
            item['generalTips'] = body['generalTips']
        
        
        advisory_rules_table.put_item(Item=item)
        
        return {
            "statusCode": 200,
            "headers": {
                "Content-Type": "application/json",
                "Access-Control-Allow-Origin": "*",
                "Access-Control-Allow-Headers": "Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token",
                "Access-Control-Allow-Methods": "PUT,OPTIONS"
            },
            "body": json.dumps({
                "message": "Crop rule updated successfully",
                "cropType": body['cropType']
            })
        }
        
    except json.JSONDecodeError:
        return {
            "statusCode": 400,
            "headers": {
                "Content-Type": "application/json",
                "Access-Control-Allow-Origin": "*",
                "Access-Control-Allow-Headers": "Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token",
                "Access-Control-Allow-Methods": "PUT,OPTIONS"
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
                "Access-Control-Allow-Methods": "PUT,OPTIONS"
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
                "Access-Control-Allow-Methods": "PUT,OPTIONS"
            },
            "body": json.dumps({"error": f"Internal server error: {str(e)}"})
        }
