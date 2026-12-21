#!/bin/bash

AWS="aws --endpoint-url=http://localhost:4566"

echo "1. Creating VPC (CIDR: 10.0.0.0/16)..."
VPC_ID=$($AWS ec2 create-vpc --cidr-block 10.0.0.0/16 --query 'Vpc.VpcId' --output text)
echo "✅ VPC Created: $VPC_ID"

echo "2. Creating a Public Subnet (CIDR: 10.0.1.0/24)..."
SUBNET_ID=$($AWS ec2 create-subnet --vpc-id $VPC_ID --cidr-block 10.0.1.0/24 --query 'Subnet.SubnetId' --output text)
echo "✅ Subnet Created: $SUBNET_ID"

echo "3. Creating an Internet Gateway..."
IGW_ID=$($AWS ec2 create-internet-gateway --query 'InternetGateway.InternetGatewayId' --output text)
echo "✅ Internet Gateway Created: $IGW_ID"

echo "4. Attaching Internet Gateway to VPC..."
$AWS ec2 attach-internet-gateway --vpc-id $VPC_ID --internet-gateway-id $IGW_ID
echo "✅ Internet Gateway Attached."

echo "5. Creating a Custom Route Table..."
ROUTE_TABLE_ID=$($AWS ec2 create-route-table --vpc-id $VPC_ID --query 'RouteTable.RouteTableId' --output text)
echo "✅ Route Table Created: $ROUTE_TABLE_ID"

echo "6. Adding Route to the Internet (0.0.0.0/0 via IGW)..."
$AWS ec2 create-route --route-table-id $ROUTE_TABLE_ID --destination-cidr-block 0.0.0.0/0 --gateway-id $IGW_ID > /dev/null
echo "✅ Internet Route Added."

echo "7. Associating Route Table with Subnet (Making it Public)..."
$AWS ec2 associate-route-table --subnet-id $SUBNET_ID --route-table-id $ROUTE_TABLE_ID > /dev/null
echo "✅ Subnet is now officially a PUBLIC subnet!"

echo "========================================="
echo "🎉 VPC Infrastructure Successfully Built!"
echo "========================================="
