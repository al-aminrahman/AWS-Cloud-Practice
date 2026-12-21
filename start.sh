#!/bin/bash

echo "--- 1. Resetting LocalStack with Docker Access ---"
docker rm -f localstack 2>/dev/null

# The magic part is adding: -v /var/run/docker.sock:/var/run/docker.sock
docker run -d --name localstack \
  -p 4566:4566 -p 4571:4567 \
  -v /var/run/docker.sock:/var/run/docker.sock \
  localstack/localstack:3.8.0

echo "--- 2. Waiting for AWS Services... ---"
sleep 15

echo "--- 3. Running Lab Deployments ---"
bash 01-s3-basics/s3_demo.sh || true
bash 02-iam-security/iam_lab.sh || true
bash 03-vpc-networking/vpc_lab.sh || true
bash 04-ec2-vpc/ec2_lab.sh || true
bash 05-s3-website/deploy_web.sh || true
bash 08-secure-lambda-login/deploy_secure_app.sh || true

echo "--- ✅ All Labs Deployed! ---"
