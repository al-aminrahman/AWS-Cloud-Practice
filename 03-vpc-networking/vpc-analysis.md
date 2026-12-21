# Lab 03: Virtual Private Cloud (VPC) Infrastructure

## Architecture Built
Using the AWS CLI (via LocalStack), I programmatically constructed a custom multi-tier network topology:
1. **VPC**: Created isolated network space (`10.0.0.0/16`).
2. **Subnet**: Created a segmented subnet (`10.0.1.0/24`).
3. **Internet Gateway**: Provisioned `IGW` and attached it to the VPC to enable external internet connectivity.
4. **Route Table**: Created a custom routing table and added a default route (`0.0.0.0/0`) pointing to the Internet Gateway.
5. **Public Subnet Association**: Associated the route table with the subnet, transforming it into a **Public Subnet**.

## Key AWS CLI Commands Used
- `aws ec2 create-vpc`
- `aws ec2 create-subnet`
- `aws ec2 create-internet-gateway`
- `aws ec2 attach-internet-gateway`
- `aws ec2 create-route-table`
- `aws ec2 create-route`
- `aws ec2 associate-route-table`

## Interview Takeaway
*"In AWS, a subnet is private by default. To make it a Public Subnet, you must attach an Internet Gateway to the VPC, create a Route Table with a route targeting `0.0.0.0/0` via the IGW, and associate that Route Table with the subnet. This provides the path for public inbound and outbound traffic."*
