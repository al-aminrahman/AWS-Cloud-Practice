# AWS Cloud Practice & LocalStack Labs

This repository contains my hands-on labs for AWS Cloud Engineering using **LocalStack** to simulate AWS services locally.

## Project Structure

```text
.
├── 01-s3-basics        # S3 Bucket creation, file upload, and versioning
├── 02-iam-security     # IAM User creation & custom JSON policies
├── 03-vpc-networking   # Custom VPC, Subnets, IGW, and Route Tables
├── 04-ec2-vpc          # EC2 instance deployment in a custom VPC
├── 05-s3-website       # S3 Static Website Hosting
├── README.md           # Documentation
└── start.sh            # Orchestration script to run all labs
Quick Start
To deploy the entire lab environment locally:


# Ensure Docker Desktop is running
bash start.sh
Learning Pillars Covered
AWS Storage: S3 buckets, object versioning, and static web hosting.
AWS Security: IAM users, roles, and least-privilege JSON policies.
AWS Networking: Custom VPCs, public subnets, Internet Gateways, and Route Tables.
AWS Compute: EC2 instance provisioning and Security Groups.
Automation: Shell scripting with the AWS CLI.
