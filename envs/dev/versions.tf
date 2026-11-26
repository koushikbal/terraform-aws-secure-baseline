terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Remote state. Create the bucket once, then uncomment.
  # backend "s3" {
  #   bucket       = "my-terraform-state-123456789012"
  #   key          = "secure-baseline/dev/terraform.tfstate"
  #   region       = "ca-central-1"
  #   encrypt      = true
  #   use_lockfile = true
  # }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project     = var.project
      Environment = "dev"
      ManagedBy   = "terraform"
    }
  }
}
