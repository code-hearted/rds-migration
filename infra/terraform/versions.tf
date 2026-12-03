terraform {
  # 1.11+ is required for write-only arguments (password_wo / value_wo),
  # which keep the database password out of the Terraform state file.
  required_version = ">= 1.11"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7"
    }
  }

  # Local state by default. For shared use, configure an S3 backend:
  #   cp backend.hcl.example backend.hcl && terraform init -backend-config=backend.hcl
  # and uncomment the line below.
  # backend "s3" {}
}
