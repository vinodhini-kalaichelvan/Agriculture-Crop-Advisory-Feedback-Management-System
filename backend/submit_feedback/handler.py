import json
import os
from datetime import datetime
import boto3
from botocore.exceptions import ClientError

# Get AWS region from environment variable (set by Lambda) or default to us-east-1
aws_region = os.environ.get('AWS_REGION', 'us-east-1')

dynamodb = boto3.resource('dynamodb', region_name=aws_region)
comprehend = boto3.client('comprehend', region_name=aws_region)
sns = boto3.client('sns', region_name=aws_region)

def lambda_handler(event, context):
    try:
        # Parse request body
        body = json.loads(event.get('body', '{}'))
        
        # Required fields
        required_fields = ['feedbackId', 'farmerId', 'cropType', 'country', 'region', 'feedbackText']
        
        # Validate required fields
        for field in required_fields:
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
        
        feedback_text = body['feedbackText']
        
        if not feedback_text or len(feedback_text.strip()) == 0:
            return {
                "statusCode": 400,
                "headers": {
                    "Content-Type": "application/json",
                    "Access-Control-Allow-Origin": "*",
                    "Access-Control-Allow-Headers": "Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token",
                    "Access-Control-Allow-Methods": "POST,OPTIONS"
                },
                "body": json.dumps({"error": "feedbackText cannot be empty"})
            }
        
        # Get table name and SNS topic ARN from environment variables
        feedback_table_name = os.environ.get('FEEDBACK_TABLE_NAME', os.environ.get('FEEDBACK_TABLE', 'FeedbackTable'))
        sns_topic_arn = os.environ.get('SNS_TOPIC_ARN', '')
        
        feedback_table = dynamodb.Table(feedback_table_name)
        
        # Call Amazon Comprehend for sentiment analysis with error handling
        sentiment = "UNKNOWN"
        sentiment_score = {}
        analyzed_at = datetime.utcnow().isoformat() + 'Z'
        
        try:
            comprehend_response = comprehend.detect_sentiment(
                Text=feedback_text,
                LanguageCode='en'
            )
            
            sentiment = comprehend_response['Sentiment']
            sentiment_score = comprehend_response['SentimentScore']
            
        except ClientError as comprehend_error:
            # Log Comprehend error but don't fail the request
            print(f"Comprehend error: {str(comprehend_error)}")
            sentiment = "UNKNOWN"
            sentiment_score = {
                'Positive': 0.0,
                'Negative': 0.0,
                'Neutral': 0.0,
                'Mixed': 0.0
            }
        except Exception as comprehend_error:
            # Log any other Comprehend errors
            print(f"Comprehend error: {str(comprehend_error)}")
            sentiment = "UNKNOWN"
            sentiment_score = {
                'Positive': 0.0,
                'Negative': 0.0,
                'Neutral': 0.0,
                'Mixed': 0.0
            }
        
        # Prepare feedback item
        feedback_item = {
            'feedbackId': body['feedbackId'],
            'farmerId': body['farmerId'],
            'cropType': body['cropType'],
            'country': body['country'],
            'region': body['region'],
            'feedbackText': feedback_text,
            'sentiment': sentiment,
            'sentimentScore': {
                'Positive': str(sentiment_score.get('Positive', 0)),
                'Negative': str(sentiment_score.get('Negative', 0)),
                'Neutral': str(sentiment_score.get('Neutral', 0)),
                'Mixed': str(sentiment_score.get('Mixed', 0))
            },
            'analyzedAt': analyzed_at,
            'createdAt': datetime.utcnow().isoformat() + 'Z'
        }
        
        # Store feedback in DynamoDB
        feedback_table.put_item(Item=feedback_item)
        
        # If sentiment is NEGATIVE, publish SNS notification
        if sentiment == 'NEGATIVE' and sns_topic_arn:
            try:
                sns_message = f"""Negative Crop Advisory Feedback Alert

Farmer ID: {body['farmerId']}
Crop Type: {body['cropType']}
Country: {body['country']}
Region: {body['region']}
Sentiment: {sentiment}

Feedback Text:
{feedback_text}"""
                
                sns.publish(
                    TopicArn=sns_topic_arn,
                    Subject='Negative Crop Advisory Feedback Alert',
                    Message=sns_message
                )
            except ClientError as sns_error:
                # Log SNS error but don't fail the request
                print(f"SNS publish error: {str(sns_error)}")
        
        return {
            "statusCode": 200,
            "headers": {
                "Content-Type": "application/json",
                "Access-Control-Allow-Origin": "*",
                "Access-Control-Allow-Headers": "Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token",
                "Access-Control-Allow-Methods": "POST,OPTIONS"
            },
            "body": json.dumps({
                "message": "Feedback submitted successfully",
                "sentiment": sentiment
            })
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
            "body": json.dumps({"error": f"AWS service error: {str(e)}"})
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
