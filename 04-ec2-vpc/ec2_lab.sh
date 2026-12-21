#!/bin/bash

AWS="aws --endpoint-url=http://localhost:4566"

echo "1. Creating Custom VPC (10.0.0.0/16)..."
VPC_ID=$($AWS ec2 create-vpc --cidr-block 10.0.0.0/16 --query 'Vpc.VpcId' --output text)
echo "✅ VPC ID: $VPC_ID"

echo "2. Creating Public Subnet (10.0.1.0/24)..."
SUBNET_ID=$($AWS ec2 create-subnet --vpc-id $VPC_ID --cidr-block 10.0.1.0/24 --query 'Subnet.SubnetId' --output text)
echo "✅ Subnet ID: $SUBNET_ID"

echo "3. Attaching Internet Gateway & Setting up Routing..."
IGW_ID=$($AWS ec2 create-internet-gateway --query 'InternetGateway.InternetGatewayId' --output text)
$AWS ec2 attach-internet-gateway --vpc-id $VPC_ID --internet-gateway-id $IGW_ID > /dev/null

RTB_ID=$($AWS ec2 create-route-table --vpc-id $VPC_ID --query 'RouteTable.RouteTableId' --output text)
$AWS ec2 create-route --route-table-id $RTB_ID --destination-cidr-block 0.0.0.0/0 --gateway-id $IGW_ID > /dev/null
$AWS ec2 associate-route-table --subnet-id $SUBNET_ID --route-table-id $RTB_ID > /dev/null
echo "✅ Public Network Path Established (IGW + Route Table)"

echo "4. Creating Security Group in Custom VPC..."
SG_ID=$($AWS ec2 create-security-group \
    --group-name "web-server-sg" \
    --description "Allow SSH and HTTP Traffic" \
    --vpc-id $VPC_ID \
    --query 'GroupId' --output text)
echo "✅ Security Group ID: $SG_ID"

echo "5. Authorizing Inbound Rules (Port 22 & Port 80)..."
$AWS ec2 authorize-security-group-ingress --group-id $SG_ID --protocol tcp --port 22 --cidr 0.0.0.0/0 > /dev/null
$AWS ec2 authorize-security-group-ingress --group-id $SG_ID --protocol tcp --port 80 --cidr 0.0.0.0/0 > /dev/null
echo "✅ Inbound Rules Added: SSH (22) and HTTP (80) Allowed"

echo "6. Launching EC2 Instance into Custom Subnet..."
INSTANCE_ID=$($AWS ec2 run-instances \
    --image-id ami-12345678 \
    --instance-type t3.micro \
    --subnet-id $SUBNET_ID \
    --security-group-ids $SG_ID \
    --count 1 \
    --query 'Instances[0].InstanceId' --output text)
echo "✅ EC2 Instance Deployed: $INSTANCE_ID"

echo "7. Inspecting Deployed Server Details..."
$AWS ec2 describe-instances --instance-ids $INSTANCE_ID \
    --query 'Reservations[0].Instances[0].[InstanceId,InstanceType,VpcId,SubnetId,State.Name]' \
    --output table

echo "=========================================================="
echo "🎉 EC2 Compute Instance Successfully Deployed in Custom VPC!"
echo "=========================================================="
