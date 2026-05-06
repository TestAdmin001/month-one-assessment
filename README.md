# TechCorp AWS Infrastructure — Terraform Assessment

This project provisions a complete, production-style AWS infrastructure using Terraform. It includes a VPC with public/private subnets, load balancer, bastion host, web servers, and a PostgreSQL database server.

---

## Architecture Overview

```
Internet
    │
    ▼
[Application Load Balancer]  ←── public subnets (AZ-a, AZ-b)
    │
    ▼
[Web Server 1]  [Web Server 2]  ←── private subnets
    │
    ▼
[PostgreSQL DB Server]  ←── private subnet

[Bastion Host]  ←── public subnet (admin access only)
```

---

## Prerequisites

Before you begin, ensure you have:

1. **AWS Account** with IAM user that has AdministratorAccess
2. **AWS CLI** installed and configured (`aws configure`)
3. **Terraform** >= 1.3.0 installed
4. **An AWS Key Pair** created in the AWS Console (EC2 → Key Pairs)

---

## Project Structure

```
terraform-assessment/
├── main.tf                        # All AWS resource definitions
├── variables.tf                   # Variable declarations
├── outputs.tf                     # Output values after deployment
├── terraform.tfvars.example       # Example variable values
├── user_data/
│   ├── web_server_setup.sh        # Apache install script
│   └── db_server_setup.sh         # PostgreSQL install script
└── README.md                      # This file
```

---

## Deployment Steps

### Step 1 — Find Your Public IP Address

You need your IP to restrict Bastion SSH access. Run this in your terminal:
```bash
curl ifconfig.me
```
Note the IP — you'll need it in the next step.

### Step 2 — Create Your Variables File

Copy the example file:
```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with your real values:
```hcl
aws_region            = "us-east-1"
web_instance_type     = "t3.micro"
bastion_instance_type = "t3.micro"
db_instance_type      = "t3.small"
key_pair_name         = "my-key-pair"        # Your actual key pair name
my_ip_address         = "105.112.45.20/32"   # Your actual IP from Step 1
```

### Step 3 — Initialize Terraform

```bash
terraform init
```
This downloads the AWS provider plugin.

### Step 4 — Preview the Plan

```bash
terraform plan
```
Review the output — it shows exactly what will be created. **Take a screenshot of this output.**

### Step 5 — Deploy the Infrastructure

```bash
terraform apply
```
Type `yes` when prompted. This takes about **5–10 minutes**.

**Take a screenshot when it shows "Apply complete!"**

The outputs will show:
- `bastion_public_ip` — your bastion's IP
- `load_balancer_dns_name` — your ALB URL
- `vpc_id` — your VPC ID

---

## Accessing the Infrastructure

### Access the Web Application

Open your browser and go to:
```
http://<load_balancer_dns_name>
```
You should see the TechCorp web page showing instance info.

### SSH into the Bastion Host

```bash
ssh -i /path/to/your-key.pem ec2-user@<bastion_public_ip>
```

### SSH from Bastion to Web Servers

Once inside the bastion, connect to web servers using the password set during setup:
```bash
ssh ec2-user@<web_server_1_private_ip>
# Password: TechCorp@2024!
```

### SSH from Bastion to Database Server

```bash
ssh ec2-user@<db_server_private_ip>
# Password: TechCorp@2024!
```

### Connect to PostgreSQL

Once logged into the DB server:
```bash
psql -U techcorp_user -d techcorp_db -h localhost
# Password: TechCorp@DB2024!

# Verify it works:
SELECT * FROM health_check;
```

---

## Viewing Outputs Again

To view the outputs at any time after deployment:
```bash
terraform output
```

---

## Cleanup — Destroying the Infrastructure

⚠️ This will permanently delete all created resources and stop AWS charges.

```bash
terraform destroy
```
Type `yes` when prompted. This takes about 5 minutes.

---

## Credentials Reference

| Server       | Username      | Password          |
|-------------|---------------|-------------------|
| Web Server  | ec2-user      | TechCorp@2024!    |
| DB Server   | ec2-user      | TechCorp@2024!    |
| PostgreSQL  | techcorp_user | TechCorp@DB2024!  |

> ⚠️ These are assessment credentials only. Never use simple passwords in production.

---

## Troubleshooting

**Terraform init fails:** Check your internet connection and that Terraform is installed (`terraform -v`).

**AWS credentials error:** Run `aws configure` and enter your Access Key ID and Secret.

**SSH connection refused to bastion:** Check that `my_ip_address` in `terraform.tfvars` matches your current public IP exactly.

**Web page not loading via ALB:** Wait 2–3 minutes after `apply` completes — the instances need time to run their setup scripts. Health checks must pass before ALB forwards traffic.

**Can't SSH from bastion to web/db servers:** Confirm password authentication is enabled. If a server just launched, wait 2 minutes for the user_data script to complete.
