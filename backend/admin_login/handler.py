import json
import os
import hashlib
import boto3
from botocore.exceptions import ClientError

dynamodb = boto3.resource('dynamodb')


def _response(status, body):
    return {
        "statusCode": status,
        "headers": {
            "Content-Type": "application/json",
            "Access-Control-Allow-Origin": "*",
            "Access-Control-Allow-Headers": "Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token",
            "Access-Control-Allow-Methods": "POST,OPTIONS"
        },
        "body": json.dumps(body)
    }


def lambda_handler(event, context):
    try:
        body = json.loads(event.get('body', '{}'))

        username = body.get('username', '').strip()
        password = body.get('password', '').strip()

        if not username or not password:
            return _response(400, {"error": "Username and password are required"})

        admin_users_table_name = os.environ.get('ADMIN_USERS_TABLE_NAME', 'AdminUsersTable')
        admin_users_table = dynamodb.Table(admin_users_table_name)
        password_hash = hashlib.sha256(password.encode()).hexdigest()

        try:
            response = admin_users_table.get_item(Key={'username': username})

            if 'Item' not in response:
                return _response(401, {"error": "Invalid username or password"})

            admin_user = response['Item']
            stored_password_hash = admin_user.get('passwordHash')

            if password_hash != stored_password_hash:
                return _response(401, {"error": "Invalid username or password"})

            return _response(200, {
                "message": "Login successful",
                "username": username
            })

        except ClientError as e:
            return _response(500, {"error": f"DynamoDB error: {str(e)}"})

    except json.JSONDecodeError:
        return _response(400, {"error": "Invalid JSON in request body"})
    except Exception as e:
        return _response(500, {"error": f"Internal server error: {str(e)}"})
