#!/bin/bash

echo "--- 1. Resetting LocalStack ---"
docker rm -f localstack 2>/dev/null
docker run -d --name localstack -p 4566:4566 localstack/localstack:3.8.0

echo "--- 2. Waiting for AWS Services... ---"
sleep 15

echo "--- 3. Running Lab Deployments ---"
# We add '|| true' so the script keeps going even if one lab fails
bash 02-iam-security/iam_lab.sh || true
bash 03-vpc-networking/vpc_lab.sh || true
bash 04-ec2-vpc/ec2_lab.sh || true
bash 05-s3-website/deploy_web.sh || true

echo "--- ✅ All Labs Deployed! ---"
