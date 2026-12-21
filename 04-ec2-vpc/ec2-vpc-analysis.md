# Lab 04: EC2 Deployment in Custom VPC Architecture

## Architecture Built
In this lab, I provisioned an end-to-end compute and networking stack:
1. **Network Layer**: Custom VPC (`10.0.0.0/16`), Public Subnet (`10.0.1.0/24`), Internet Gateway, and Route Table.
2. **Security Layer**: Custom Security Group tied to the VPC with inbound rules for SSH (port 22) and HTTP (port 80).
3. **Compute Layer**: EC2 `t3.micro` instance explicitly targeted to launch inside the custom Public Subnet using the custom Security Group.

## Key AWS CLI Commands Used
- `aws ec2 create-security-group`
- `aws ec2 authorize-security-group-ingress`
- `aws ec2 run-instances --subnet-id <id> --security-group-ids <id>`
- `aws ec2 describe-instances`

## Interview Answer
*"When launching EC2 instances in production, I never use the default VPC. I create a custom VPC with public and private subnets. I attach instance-level Security Groups to restrict traffic only to required ports (e.g., port 80/443 for web, port 22 for SSH from bastion/admin IPs), and explicitly launch the instance into the designated subnet ID."*
