#!/bin/bash

AWS="aws --endpoint-url=http://localhost:4566"
TABLE_NAME="SecureUsers"
FUNCTION_NAME="SecureAuthFunction"

echo "1. Cleaning up old resources..."
$AWS lambda delete-function --function-name $FUNCTION_NAME 2>/dev/null
$AWS dynamodb delete-table --table-name $TABLE_NAME 2>/dev/null

echo "2. Creating Custom KMS Encryption Key..."
KEY_ID=$($AWS kms create-key --description "KMS Key for Auth Database" --query 'KeyMetadata.KeyId' --output text)
echo "✅ KMS Key Created"

echo "3. Creating Encrypted DynamoDB Table..."
$AWS dynamodb create-table \
    --table-name $TABLE_NAME \
    --attribute-definitions AttributeName=Email,AttributeType=S \
    --key-schema AttributeName=Email,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST \
    --sse-specification Enabled=true,SSEType=KMS,KMSMasterKeyId=$KEY_ID > /dev/null
echo "✅ DynamoDB Ready"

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
echo "✅ Lambda Ready"

echo "6. Creating REST API (Free Version)..."
API_ID=$($AWS apigateway create-rest-api --name 'AuthAPI' --query 'id' --output text)

# Get the Root Resource ID
PARENT_ID=$($AWS apigateway get-resources --rest-api-id $API_ID --query 'items[0].id' --output text)

# Create /login and /register resources
REG_ID=$($AWS apigateway create-resource --rest-api-id $API_ID --parent-id $PARENT_ID --path-part register --query 'id' --output text)
LOG_ID=$($AWS apigateway create-resource --rest-api-id $API_ID --parent-id $PARENT_ID --path-part login --query 'id' --output text)

# Attach POST methods to both
$AWS apigateway put-method --rest-api-id $API_ID --resource-id $REG_ID --http-method POST --authorization-type "NONE" > /dev/null
$AWS apigateway put-method --rest-api-id $API_ID --resource-id $LOG_ID --http-method POST --authorization-type "NONE" > /dev/null

# Link them to Lambda
$AWS apigateway put-integration --rest-api-id $API_ID --resource-id $REG_ID --http-method POST --type AWS_PROXY --integration-http-method POST --uri arn:aws:apigateway:us-east-1:lambda:path/2015-03-31/functions/arn:aws:lambda:us-east-1:000000000000:function:$FUNCTION_NAME/invocations > /dev/null
$AWS apigateway put-integration --rest-api-id $API_ID --resource-id $LOG_ID --http-method POST --type AWS_PROXY --integration-http-method POST --uri arn:aws:apigateway:us-east-1:lambda:path/2015-03-31/functions/arn:aws:lambda:us-east-1:000000000000:function:$FUNCTION_NAME/invocations > /dev/null

# Deploy the API
$AWS apigateway create-deployment --rest-api-id $API_ID --stage-name prod > /dev/null

echo "✅ API Gateway Endpoint Ready!"
echo "📍 API Base URL: http://localhost:4566/restapis/$API_ID/prod/_user_request_"

echo "=========================================================="
echo "🎉 Full-Stack Auth Architecture Deployed (Free Version)!"
echo "=========================================================="
