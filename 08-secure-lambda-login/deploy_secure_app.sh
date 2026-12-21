#!/bin/bash

AWS="aws --endpoint-url=http://localhost:4566"
TABLE_NAME="SecureUsers"
FUNCTION_NAME="SecureAuthFunction"

echo "1. Cleaning up old resources..."
$AWS lambda delete-function --function-name $FUNCTION_NAME 2>/dev/null
$AWS dynamodb delete-table --table-name $TABLE_NAME 2>/dev/null

echo "2. Creating Custom KMS Encryption Key..."
KEY_ID=$($AWS kms create-key --description "KMS Key for Auth Database" --query 'KeyMetadata.KeyId' --output text)

echo "3. Creating Encrypted DynamoDB Table..."
$AWS dynamodb create-table \
    --table-name $TABLE_NAME \
    --attribute-definitions AttributeName=Email,AttributeType=S \
    --key-schema AttributeName=Email,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST \
    --sse-specification Enabled=true,SSEType=KMS,KMSMasterKeyId=$KEY_ID > /dev/null

echo "4. Creating IAM Role for Lambda..."
TRUST_POLICY='{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Principal":{"Service":"lambda.amazonaws.com"},"Action":"sts:AssumeRole"}]}'
ROLE_ARN=$($AWS iam create-role --role-name LambdaAuthExecutionRole --assume-role-policy-document "$TRUST_POLICY" --query 'Role.Arn' --output text)

echo "5. Packaging & Deploying Python Lambda Function..."
cd 08-secure-lambda-login
zip -q function.zip lambda_function.py
cd ..

$AWS lambda create-function \
    --function-name $FUNCTION_NAME \
    --runtime python3.9 \
    --role $ROLE_ARN \
    --handler lambda_function.lambda_handler \
    --zip-file fileb://08-secure-lambda-login/function.zip \
    --environment "Variables={TABLE_NAME=$TABLE_NAME}" > /dev/null

echo "6. Creating API Gateway (HTTP API)..."
API_ID=$($AWS apigatewayv2 create-api \
    --name "AuthApi" \
    --protocol-type HTTP \
    --target "arn:aws:lambda:us-east-1:000000000000:function:$FUNCTION_NAME" \
    --query 'ApiId' --output text)

API_ENDPOINT="http://localhost:4566/restapis/$API_ID/quagga/_user_request_"
echo "✅ API Gateway Endpoint Ready!"
echo "📍 Register Route: $API_ENDPOINT/register"
echo "📍 Login Route:    $API_ENDPOINT/login"

echo "=========================================================="
echo "🎉 Full-Stack Serverless Auth Architecture Deployed!"
echo "=========================================================="
