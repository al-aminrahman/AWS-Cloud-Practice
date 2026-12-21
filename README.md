AWS Cloud Practice: LocalStack-Powered Engineering Lab
This repository documents the construction of a fully automated, offline-resilient AWS environment. I have successfully bypassed the need for a physical cloud account by architecting a local simulator capable of running complex full-stack serverless applications.

🛠 Technical Problem-Solving Journal
In building this lab, I encountered and resolved several critical system-level and architectural blockers:

1. The "Docker-in-Docker" Lambda Failure
The Problem: When attempting to invoke AWS Lambda, the function entered a Failed state. System logs revealed: "StateReason": "Error while creating lambda: Docker not available".
The Root Cause: LocalStack runs inside a Docker container. To execute a Lambda function, it must spawn its own "child" container for the Python runtime. It was isolated from my machine's Docker engine.
The Solution: Implemented Unix Socket Mounting. I modified the startup orchestration to map the host's Docker socket to the container: -v /var/run/docker.sock:/var/run/docker.sock. This allowed LocalStack to communicate with the host's Docker daemon to orchestrate Lambda runtimes.
2. API Gateway "Pro Feature" Conflict
The Problem: My initial deployment script used apigatewayv2 (HTTP APIs), which failed with an InternalFailure because it is a Pro-tier feature in the simulator.
The Root Cause: Modern AWS tutorials often favor v2 APIs, but LocalStack Community Edition restricts these.
The Solution: I re-engineered the architecture to use REST API (v1) primitives. I manually constructed the API resources, methods, and integrations using the lower-level apigateway commands, achieving a 100% functional public endpoint on the Free tier.
3. Cross-Origin Resource Sharing (CORS) Blockage
The Problem: The browser UI failed to connect to the backend, throwing TypeErrors in the console, despite curl tests passing perfectly in the terminal.
The Root Cause: The browser's security model blocked the local file:// frontend from communicating with the http://localhost backend because the Lambda function was not sending the required security headers.
The Solution: I modified the Python Lambda logic to manually inject Access-Control-Allow-Origin: "*" and Access-Control-Allow-Methods into the JSON response. I also added a dedicated OPTIONS method handler in the API Gateway to handle browser "pre-flight" requests.
4. Idempotency & Power Outage Resilience
The Problem: Frequent local power outages meant the temporary LocalStack state was lost, requiring 15+ manual commands to rebuild the VPC, IAM, and Database every time the laptop restarted.
The Solution: I developed a Master Orchestration Script (start.sh). This script utilizes Idempotency logic—it checks for the existence of resources before creation and uses bash error-handling (|| true) to ensure a "One-Click" environment recovery in under 20 seconds.
📂 Architecture Portfolio
Folder	Service Focus	Key Achievement
01-s3-basics	Storage	Implemented Object Versioning and Lifecycle policies via CLI.
02-iam-security	Security	Engineered "Least-Privilege" access using custom JSON policies.
03-vpc-networking	Networking	Constructed a custom VPC with Public Subnets and Internet Gateway.
04-ec2-vpc	Compute	Provisioned EC2 instances inside a custom-routed virtual network.
08-secure-auth	Full-Stack	The Master Lab: A secure Register/Login portal with KMS Encryption.
🧪 Featured Deployment: Encrypted Auth Portal
I built a real-world serverless application that securely manages user credentials.

Logic: Python 3.9 Lambda with dual-route handling (/login & /register).
Security: AWS KMS (Key Management Service) provides encryption-at-rest for the database.
Database: Amazon DynamoDB stores user items with unique Partition Keys.
Entry Point: Amazon API Gateway serves as the RESTful bridge to the web browser.
🚀 How to Run
Ensure WSL2 (Ubuntu) and Docker Desktop are running, then:


git clone https://github.com/al-aminrahman/AWS-Cloud-Practice.git
cd AWS-Cloud-Practice
bash start.sh
After deployment, copy the API ID to index.html and open in your browser.

Developed by Al-Amin Rahman — Aspiring AWS Cloud Engineer
