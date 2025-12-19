import json
import os
import boto3
from botocore.exceptions import ClientError

dynamodb = boto3.resource('dynamodb')

def lambda_handler(event, context):
    try:
        
        query_params = event.get('queryStringParameters') or {}
        farmer_id = query_params.get('farmerId')
        
        if not farmer_id:
            return {
                "statusCode": 400,
                "headers": {
                    "Content-Type": "application/json",
                    "Access-Control-Allow-Origin": "*",
                    "Access-Control-Allow-Headers": "Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token",
                    "Access-Control-Allow-Methods": "GET,OPTIONS"
                },
                "body": json.dumps({"error": "Missing required parameter: farmerId"})
            }
        
        
        crop_details_table_name = os.environ.get('CROP_DETAILS_TABLE_NAME', 'CropDetailsTable')
        advisory_rules_table_name = os.environ.get('ADVISORY_RULES_TABLE_NAME', 'AdvisoryRulesTable')
        
        crop_details_table = dynamodb.Table(crop_details_table_name)
        advisory_rules_table = dynamodb.Table(advisory_rules_table_name)
        
        
        response = crop_details_table.get_item(Key={'farmerId': farmer_id})
        
        if 'Item' not in response:
            return {
                "statusCode": 404,
                "headers": {
                    "Content-Type": "application/json",
                    "Access-Control-Allow-Origin": "*",
                    "Access-Control-Allow-Headers": "Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token",
                    "Access-Control-Allow-Methods": "GET,OPTIONS"
                },
                "body": json.dumps({"error": "Farmer not found"})
            }
        
        farmer_data = response['Item']
        crop_type = farmer_data.get('cropType')
        crop_type_capitalized = crop_type.capitalize() if crop_type else None
        region = farmer_data.get('region', '').lower()
        country = farmer_data.get('country', '').lower()
        
        
        rules_response = advisory_rules_table.get_item(Key={'cropType': crop_type_capitalized})
        
        if 'Item' not in rules_response:
            return {
                "statusCode": 404,
                "headers": {
                    "Content-Type": "application/json",
                    "Access-Control-Allow-Origin": "*",
                    "Access-Control-Allow-Headers": "Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token",
                    "Access-Control-Allow-Methods": "GET,OPTIONS"
                },
                "body": json.dumps({"error": f"Advisory rules not found for crop type: {crop_type}"})
            }
        
        rules = rules_response['Item']
        
       
        advisory_parts = []
        
        
        if 'generalTips' in rules:
            advisory_parts.append(f"General Tips: {rules['generalTips']}")
        
        if 'preferredSoil' in rules:
            advisory_parts.append(f"Preferred Soil: {rules['preferredSoil']}")
        
        if 'waterRecommendation' in rules:
            advisory_parts.append(f"Water Recommendation: {rules['waterRecommendation']}")
        
        if 'growthStageAdvice' in rules:
            advisory_parts.append(f"Growth Stage Advice: {rules['growthStageAdvice']}")
        
        if 'fertilizerAdvice' in rules:
            advisory_parts.append(f"Fertilizer Advice: {rules['fertilizerAdvice']}")
        
        
        region_modifiers = {
            'south': 'Southern regions typically have warmer climates. Consider heat-tolerant varieties.',
            'east': 'Eastern regions may experience more rainfall. Ensure proper drainage.',
            'west': 'Western regions often have drier conditions. Focus on water conservation.'
        }
        
        if region in region_modifiers:
            advisory_parts.append(f"Region-Specific: {region_modifiers[region]}")
        
        
        country_adjustments = {
            'india': 'For India: Consider monsoon patterns and traditional farming practices.',
            'canada': 'For Canada: Account for shorter growing seasons and frost dates.',
            'australia': 'For Australia: Be mindful of drought conditions and water restrictions.'
        }
        
        if country in country_adjustments:
            advisory_parts.append(f"Country-Specific: {country_adjustments[country]}")
        
        advisory_text = "\n".join(advisory_parts)
        
        return {
            "statusCode": 200,
            "headers": {
                "Content-Type": "application/json",
                "Access-Control-Allow-Origin": "*",
                "Access-Control-Allow-Headers": "Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token",
                "Access-Control-Allow-Methods": "GET,OPTIONS"
            },
            "body": json.dumps({
                "farmerId": farmer_id,
                "cropType": crop_type,
                "advisory": advisory_text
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
