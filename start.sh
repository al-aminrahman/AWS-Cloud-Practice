#!/bin/bash

echo "Starting LocalStack mock cloud environment..."
docker rm -f localstack 2>/dev/null
docker run -d --name localstack -p 4566:4566 localstack/localstack:3.8.0

echo "Waiting 12 seconds for services to initialize..."
sleep 12

# Set mock credentials
export AWS_ACCESS_KEY_ID="test"
export AWS_SECRET_ACCESS_KEY="test"
export AWS_DEFAULT_REGION="us-east-1"

echo "Testing connection to LocalStack S3..."
aws --endpoint-url=http://localhost:4566 s3 ls

echo "========================================="
echo "🚀 LocalStack is up and ready for labs! 🚀"
echo "========================================="
