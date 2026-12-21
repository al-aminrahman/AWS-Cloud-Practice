import json
import boto3
import os

dynamodb = boto3.client('dynamodb')
TABLE_NAME = os.environ.get('TABLE_NAME', 'SecureUsers')

def lambda_handler(event, context):
    print(f"Received event: {json.dumps(event)}")
    
    path = event.get('path', '')
    body = event.get('body', {})
    if isinstance(body, str):
        try:
            body = json.loads(body)
        except:
            body = {}
            
    email = body.get('email')
    password = body.get('password')
    
    if not email or not password:
        return {
            "statusCode": 400,
            "body": json.dumps({"error": "Email and password are required!"})
        }
        
    # ROUTE 1: REGISTER
    if 'register' in path:
        try:
            existing = dynamodb.get_item(TableName=TABLE_NAME, Key={'Email': {'S': email}})
            if 'Item' in existing:
                return {
                    "statusCode": 400,
                    "body": json.dumps({"error": "User already exists! Please log in."})
                }
                
            dynamodb.put_item(
                TableName=TABLE_NAME,
                Item={
                    'Email': {'S': email},
                    'Password': {'S': password}
                }
            )
            return {
                "statusCode": 201,
                "body": json.dumps({"message": f"🎉 Registration successful for {email}!"})
            }
        except Exception as e:
            return {"statusCode": 500, "body": json.dumps({"error": str(e)}) }

    # ROUTE 2: LOGIN
    elif 'login' in path:
        try:
            response = dynamodb.get_item(TableName=TABLE_NAME, Key={'Email': {'S': email}})
            if 'Item' not in response:
                return {
                    "statusCode": 404,
                    "body": json.dumps({"error": "User not found. Please register first."})
                }
                
            stored_password = response['Item']['Password']['S']
            if stored_password == password:
                return {
                    "statusCode": 200,
                    "body": json.dumps({"message": f"🎉 Welcome back, {email}!"})
                }
            else:
                return {
                    "statusCode": 401,
                    "body": json.dumps({"error": "Incorrect password."})
                }
        except Exception as e:
            return {"statusCode": 500, "body": json.dumps({"error": str(e)}) }
            
    return {
        "statusCode": 404,
        "body": json.dumps({"error": "Route not found."})
    }
