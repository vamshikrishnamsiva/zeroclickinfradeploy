# ZeroClickInfraDeploy

Automated, modular AWS infrastructure provisioned with **Terraform** featuring a multi-AZ VPC, public Application Load Balancer (ALB), private EC2 application instances, a Bastion host, and a Zonal NAT Gateway.

<p align="center">
  <img src="https://img.shields.io/badge/AWS-232F3E?style=for-the-badge&logo=amazonwebservices&logoColor=white" alt="AWS" />
  <img src="https://img.shields.io/badge/VPC-Multi--AZ-blue?style=for-the-badge&logo=amazon-vpc&logoColor=white" alt="VPC" />
  <img src="https://img.shields.io/badge/ALB-Layer_7-orange?style=for-the-badge&logo=awselasticloadbalancing&logoColor=white" alt="ALB" />
  <img src="https://img.shields.io/badge/Amazon_EC2-FF9900?style=for-the-badge&logo=amazonec2&logoColor=white" alt="EC2" />
  <img src="https://img.shields.io/badge/Apache_HTTP-D22128?style=for-the-badge&logo=apache&logoColor=white" alt="Apache HTTP" />
  <img src="https://img.shields.io/badge/Status-In_Progress-success?style=for-the-badge" alt="Status" />
</p>
---
## Live Demo

![ZeroClickInfraDeploy Demo](public/zeroclickinfra01.gif)

---

## Architecture Overview

```text
Internet
   │
   ▼
[ Application Load Balancer ]  (Public Subnets: us-east-1a, us-east-1b)
   │   HTTP :80  ──►  Health Check: /health (200 OK)
   ▼
[ Target Group (Round Robin) ]
   ├──► app1a (Private Subnet 1a) ──┐
   └──► app1b (Private Subnet 1b) ──┼──► [ Zonal NAT Gateway (1b) ] ──► IGW ──► Internet
                                    │
[ Bastion Host ] (Public Subnet 1a) ┘   (SSH :22 restricted to allowed_ssh_cidr)
```

### Key Components
- **Network (`modules/network`)**: Custom VPC (`10.0.0.0/16`) across `us-east-1a` and `us-east-1b`, 2 public subnets, 2 private subnets, Internet Gateway, Elastic IP, Zonal NAT Gateway, and route tables.
- **Security (`modules/security`)**: Dedicated security groups for the ALB (`alb-sg`), Bastion host (`bastion_host-sg`), and private app instances (`private_1ab-sg`) using security-group-to-security-group rules (`referenced_security_group_id`).
- **Compute (`modules/compute`)**: Internet-facing ALB, target group with `/health` check, two private EC2 instances (`app1a`, `app1b`) with encrypted `gp3` EBS volumes, IMDSv2 enforced (`http_tokens = "required"`), and gzipped `user_data_base64` (`scripts/userdata.sh`), plus a public Bastion host (`bastion_host-1a`).
- **State & Locking (`backend.tf`)**: Remote S3 backend with Terraform native state locking (`use_lockfile = true`).

---

## Prerequisites

- **Terraform** `>= 1.10.0`
- **AWS Provider** `~> 6.0`
- **AWS CLI** configured with valid credentials
- An existing EC2 Key Pair (`key_pair` in `terraform.tfvars`)
- Your public IP in CIDR format for SSH access (`allowed_ssh_cidr`)

---

## Deployment

### 1. Configure Variables
Create a gitignored `secret.auto.tfvars` file for your SSH CIDR:

```hcl
allowed_ssh_cidr = "YOUR_IP/32"
```

### 2. Initialize, Validate, and Apply

```bash
terraform init
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

### 3. Terraform Apply & Outputs

- `bastion_public_ip` — `3.239...`
- `nat_public_1b_id` — `nat-07a...`
- `nat_public_1b_public_ip` — `18.208...`
- `app1a_private_ip` / `app1b_private_ip` — Private IPs in `10.0.11.0/24` & `10.0.12.0/24`
- `alb_dns_name` / `app_url` — `http://zcid-dev-use1-alb-...`

![Terraform Apply and Outputs](public/03.png)

---

## Verification

### VPC & Subnets Resource Map
![VPC Resource Map](public/01.png)

### EC2 Instances (`app1a`, `app1b`, `bastion_host-1a`)
![EC2 Instances](public/02-04.png)

### Bastion Host Connectivity to Private Instances
![Bastion Ping to Private Instances](public/02-05.png)

### Private Subnet Outbound Internet via NAT Gateway
**`app1a` (`us-east-1a`):**
![app1a NAT Gateway Verification](public/03-01.png)

**`app1b` (`us-east-1b`):**
![app1b NAT Gateway Verification](public/03-02.png)

### ALB Round-Robin Load Balancing

**Serving from `zcid-dev-use1-app1a` (`i-091...`):**
![ALB Serving from app1a](public/04.png)

**Serving from `zcid-dev-use1-app1b` (`i-052...`):**
![ALB Serving from app1b](public/05.png)

---

## Cleanup

```bash
terraform destroy
```
