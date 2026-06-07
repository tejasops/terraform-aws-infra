terraform {
  required_version = ">= 1.3.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket         = "your-terraform-state-bucket"   # Replace with your S3 bucket name
    key            = "aws-infra/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-state-lock"           # Replace with your DynamoDB table name
    encrypt        = true
  }
}

provider "aws" {
  region = var.aws_region
}

# ─── EC2 Module ───────────────────────────────────────────────────────────────
module "ec2_instance" {
  source = "./modules/ec2"

  instance_name   = var.instance_name
  instance_type   = var.instance_type
  ami_id          = var.ami_id
  key_name        = var.key_name
  vpc_id          = var.vpc_id
  subnet_id       = var.subnet_id
  allowed_ssh_cidr = var.allowed_ssh_cidr
  environment     = var.environment
}

# ─── S3 Module ────────────────────────────────────────────────────────────────
module "s3_bucket" {
  source = "./modules/s3"

  bucket_name  = var.bucket_name
  environment  = var.environment
  enable_versioning = var.enable_versioning
}
