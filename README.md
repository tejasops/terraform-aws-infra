# AWS Infrastructure Automation with Terraform

Automated, reusable AWS infrastructure provisioning using Terraform modules. Provisions EC2 instances and S3 buckets with remote state management, encryption, and security best practices baked in.

## Architecture

```
terraform-aws-infra/
├── main.tf                  # Root module — wires EC2 + S3 modules together
├── variables.tf             # Input variable definitions
├── outputs.tf               # Output values (IPs, ARNs, etc.)
├── terraform.tfvars.example # Template for your local tfvars
├── .gitignore
└── modules/
    ├── ec2/                 # Reusable EC2 + Security Group module
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    └── s3/                  # Reusable S3 bucket module
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
```

## What It Provisions

| Resource | Details |
|---|---|
| EC2 Instance | Configurable AMI, type, key pair; encrypted gp3 root volume |
| Security Group | SSH (restricted CIDR), HTTP/HTTPS open, all egress |
| S3 Bucket | Versioning, AES-256 server-side encryption, public access blocked |
| Remote State | S3 backend + DynamoDB state locking to prevent concurrent runs |

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.3.0
- AWS CLI configured (`aws configure`)
- An existing VPC and subnet in your target region
- An S3 bucket and DynamoDB table for remote state (see setup below)

## Remote State Setup (one-time)

Create the S3 bucket and DynamoDB table for state storage before running Terraform:

```bash
# Create S3 bucket for state
aws s3api create-bucket --bucket your-terraform-state-bucket --region us-east-1

# Enable versioning on state bucket
aws s3api put-bucket-versioning \
  --bucket your-terraform-state-bucket \
  --versioning-configuration Status=Enabled

# Create DynamoDB table for state locking
aws dynamodb create-table \
  --table-name terraform-state-lock \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region us-east-1
```

Then update `main.tf` backend block with your bucket name and table name.

## Usage

### 1. Clone and configure

```bash
git clone https://github.com/tejasops/terraform-aws-infra.git
cd terraform-aws-infra

# Create your tfvars from the example
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values (VPC ID, subnet ID, etc.)
```

### 2. Initialize

```bash
terraform init
```

### 3. Plan (preview changes)

```bash
terraform plan
```

### 4. Apply

```bash
terraform apply
```

### 5. Destroy when done

```bash
terraform destroy
```

## Key Design Decisions

**Reusable modules** — EC2 and S3 logic is encapsulated in separate modules. You can call them multiple times with different variables (e.g., `dev` and `prod` environments) without duplicating code.

**Remote state with locking** — State is stored in S3 (not locally) and locked via DynamoDB. This prevents two people or two CI runs from applying simultaneously and corrupting state.

**Security defaults** — S3 buckets block all public access by default. EC2 SSH is restricted to a configurable CIDR (set it to `YOUR_IP/32`). Root volumes are encrypted.

## Outputs

After `terraform apply`, you'll see:

```
ec2_instance_id       = "i-0abc123..."
ec2_public_ip         = "54.x.x.x"
ec2_security_group_id = "sg-0abc123..."
s3_bucket_name        = "tejas-app-bucket-dev-12345"
s3_bucket_arn         = "arn:aws:s3:::tejas-app-bucket-dev-12345"
s3_bucket_region      = "us-east-1"
```

## Skills Demonstrated

- Terraform modules, variables, outputs, and remote state
- AWS EC2, S3, Security Groups, IAM-aware resource tagging
- Infrastructure-as-Code best practices (DRY, versioned state, encryption)
