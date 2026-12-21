#!/bin/bash

# Define a variable to shorten the command
AWS="aws --endpoint-url=http://localhost:4566"

echo "1. Creating IAM User 'junior-dev'..."
$AWS iam create-user --user-name junior-dev

echo "2. Creating a JSON policy file for S3 Read-Only access..."
cat > s3_read_policy.json << 'JSON'
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Action": [
                "s3:Get*",
                "s3:List*"
            ],
            "Resource": "*"
        }
    ]
}
JSON

echo "3. Publishing policy to AWS..."
POLICY_ARN=$($AWS iam create-policy \
    --policy-name S3ReadOnlyAccess \
    --policy-document file://s3_read_policy.json \
    --query 'Policy.Arn' --output text)

echo "Policy Created with ARN: $POLICY_ARN"

echo "4. Attaching policy to user 'junior-dev'..."
$AWS iam attach-user-policy \
    --user-name junior-dev \
    --policy-arn $POLICY_ARN

echo "5. Verifying attached user policies..."
$AWS iam list-attached-user-policies --user-name junior-dev

echo "✅ IAM Security Lab Completed Successfully!"
