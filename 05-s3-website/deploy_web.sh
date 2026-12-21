#!/bin/bash

# Use the AWS CLI directly
AWS="aws --endpoint-url=http://localhost:4566"
BUCKET_NAME="my-awesome-web-app"

echo "1. Creating S3 Bucket..."
$AWS s3 mb s3://$BUCKET_NAME

echo "2. Configuring Website Hosting..."
# LocalStack S3 website hosting is configured via s3api
$AWS s3api put-bucket-website --bucket $BUCKET_NAME --website-configuration '{
    "IndexDocument": {"Suffix": "index.html"},
    "ErrorDocument": {"Key": "error.html"}
}'

echo "3. Uploading index.html..."
# We must use the full path to the file inside the folder
$AWS s3 cp 05-s3-website/index.html s3://$BUCKET_NAME/index.html

echo "4. Testing Web Response..."
curl -s http://$BUCKET_NAME.s3-website.localhost.localstack.cloud:4566/ | head -n 10

echo "=========================================================="
echo "🎉 Static Web App Successfully Served from AWS S3!"
echo "=========================================================="
