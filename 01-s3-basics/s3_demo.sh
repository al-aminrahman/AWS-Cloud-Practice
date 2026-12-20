#!/bin/bash

# Shortcut for localstack
ALIAS="aws --endpoint-url=http://localhost:4566"

echo "1. Creating S3 Bucket..."
$ALIAS s3 mb s3://my-first-cloud-bucket

echo "2. Creating a sample text file..."
echo "Hello from AWS Cloud Practice Repo!" > sample.txt

echo "3. Uploading file to S3 Bucket..."
$ALIAS s3 cp sample.txt s3://my-first-cloud-bucket/sample.txt

echo "4. Listing contents of the bucket..."
$ALIAS s3 ls s3://my-first-cloud-bucket/

echo "5. Enabling Bucket Versioning..."
$ALIAS s3api put-bucket-versioning \
    --bucket my-first-cloud-bucket \
    --versioning-configuration Status=Enabled

echo "✅ S3 Basic Operations Completed Successfully!"
