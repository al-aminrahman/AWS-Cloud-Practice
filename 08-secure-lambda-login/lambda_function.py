import json
import boto3
import os

dynamodb = boto3.client('dynamodb')
TABLE_NAME = os.environ.get('TABLE_NAME', 'SecureUsers')

def lambda_handler(event, context):
    # 1. Define CORS headers for browser security
    cors_headers = {
        "Access-Control-Allow-Origin": "*",
        "Access-Control-Allow-Methods": "POST,OPTIONS",
        "Access-Control-Allow-Headers": "Content-Type"
    }

    # 2. Handle browser 'pre-flight' requests (OPTIONS)
    if event.get('httpMethod') == 'OPTIONS':
        return {
            "statusCode": 200,
            "headers": cors_headers,
            "body": ""
        }

    print(f"Received event: {json.dumps(event)}")
    
    # 3. Parse path and body
    path = event.get('path', '')
    body = event.get('body', {})
    if isinstance(body, str):
        try:
            body = json.loads(body)
        except:
            body = {}

    email = body.get('email')
    password = body.get('password')
    
    # 4. Input Validation
    if not email or not password:
        return {
            "statusCode": 400,
            "headers": cors_headers,
            "body": json.dumps({"error": "Email and password are required!"})
        }
        
    # ROUTE: REGISTER
    if 'register' in path:
        try:
            # Check if user already exists
            existing = dynamodb.get_item(TableName=TABLE_NAME, Key={'Email': {'S': email}})
            if 'Item' in existing:
                return {
                    "statusCode": 400,
                    "headers": cors_headers,
                    "body": json.dumps({"error": "User already exists! Please log in."})
                }
                
            # Save new user
            dynamodb.put_item(
                TableName=TABLE_NAME,
                Item={
                    'Email': {'S': email},
                    'Password': {'S': password}
                }
            )
            return {
                "statusCode": 201,
                "headers": cors_headers,
                "body": json.dumps({"message": f"🎉 Registration successful for {email}!"})
            }
        except Exception as e:
            return {"statusCode": 500, "headers": cors_headers, "body": json.dumps({"error": str(e)})}

    # ROUTE: LOGIN
    elif 'login' in path:
        try:
            response = dynamodb.get_item(TableName=TABLE_NAME, Key={'Email': {'S': email}})
            if 'Item' not in response:
                return {
                    "statusCode": 404,
                    "headers": cors_headers,
                    "body": json.dumps({"error": "User not found. Please register first."})
                }
                
            stored_password = response['Item']['Password']['S']
            if stored_password == password:
                return {
                    "statusCode": 200,
                    "headers": cors_headers,
                    "body": json.dumps({"message": f"🎉 Welcome back, {email}!"})
                }
            else:
                return {
                    "statusCode": 401,
                    "headers": cors_headers,
                    "body": json.dumps({"error": "Incorrect password."})
                }
        except Exception as e:
            return {"statusCode": 500, "headers": cors_headers, "body": json.dumps({"error": str(e)})}
            
    # Default 404
    return {
        "statusCode": 404,
        "headers": cors_headers,
        "body": json.dumps({"error": "Route not found."})
    }
